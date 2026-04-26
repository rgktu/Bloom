import Foundation
import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseAuth

class MediaManager: ObservableObject {
    @Published var savedImages: [UserMedia] = []
    @Published var savedSounds: [UserMedia] = []

    private let cloudName = "dbyzw701t"
    private let uploadPreset = "bloom_preset"

    var currentUserID: String {
        return Auth.auth().currentUser?.uid ?? "Guest"
    }

    private var userFolder: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let folder = paths[0].appendingPathComponent(currentUserID)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private var metadataURL: URL {
        return userFolder.appendingPathComponent("media_metadata.json")
    }

    init() {
        loadAllMedia()
    }

    func loadAllMedia() {
        loadFromDisk()
        syncWithFirestore()
    }

    func syncWithFirestore() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()

        db.collection("users").document(userId).collection("media")
            .order(by: "createdAt", descending: true)
            .getDocuments { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Firestore Fehler: \(error?.localizedDescription ?? "Unbekannt")")
                    return
                }

                let cloudMedia = documents.compactMap { doc -> UserMedia? in
                    let data = doc.data()
                    guard let url = data["fileURL"] as? String,
                          let title = data["title"] as? String,
                          let typeString = data["type"] as? String,
                          let type = UserMedia.MediaType(rawValue: typeString),
                          let idString = data["id"] as? String,
                          let id = UUID(uuidString: idString) else { return nil }

                    return UserMedia(id: id, fileName: url, title: title, type: type)
                }

                DispatchQueue.main.async {
                    self.mergeCloudMedia(cloudMedia)
                }
            }
    }

    private func mergeCloudMedia(_ cloudMedia: [UserMedia]) {
        for item in cloudMedia {
            if item.type == .image {
                if !savedImages.contains(where: { $0.id == item.id }) {
                    savedImages.append(item)
                }
            } else {
                if !savedSounds.contains(where: { $0.id == item.id }) {
                    savedSounds.append(item)
                }
            }
        }
        self.saveToDisk()
    }

    func saveMedia(url: URL, title: String, type: UserMedia.MediaType, isGuest: Bool) {
        let localFileName = "\(UUID().uuidString).\(url.pathExtension)"
        let destination = userFolder.appendingPathComponent(localFileName)

        do {
            try FileManager.default.copyItem(at: url, to: destination)
            let newMedia = UserMedia(fileName: localFileName, title: title, type: type)

            DispatchQueue.main.async {
                if type == .image { self.savedImages.insert(newMedia, at: 0) }
                else { self.savedSounds.insert(newMedia, at: 0) }
                self.saveToDisk()
            }

            if !isGuest {
                uploadToCloudinary(fileURL: url, title: title, type: type, id: newMedia.id)
            }
        } catch {
            print("Fehler beim lokalen Speichern: \(error)")
        }
    }

    private func uploadToCloudinary(fileURL: URL, title: String, type: UserMedia.MediaType, id: UUID) {
        let resourceType = (type == .sound) ? "video" : "image"
        let urlString = "https://api.cloudinary.com/v1_1/\(cloudName)/\(resourceType)/upload"

        guard let requestUrl = URL(string: urlString) else { return }
        var request = URLRequest(url: requestUrl)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        guard let fileData = try? Data(contentsOf: fileURL) else { return }

        var body = Data()
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"upload_preset\"\r\n\r\n\(uploadPreset)\r\n".data(using: .utf8)!)
        let mimeType = (type == .sound) ? "audio/mpeg" : "image/jpeg"
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"file\"\r\nContent-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let secureURL = json["secure_url"] as? String {

                DispatchQueue.main.async {
                    print("Cloudinary Upload Erfolg: \(secureURL)")
                    self.saveLinkToFirestore(url: secureURL, title: title, type: type, id: id)
                }
            }
        }.resume()
    }

    private func saveLinkToFirestore(url: String, title: String, type: UserMedia.MediaType, id: UUID) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()

        db.collection("users").document(userId).collection("media").document(id.uuidString).setData([
            "fileURL": url,
            "title": title,
            "type": type.rawValue,
            "createdAt": FieldValue.serverTimestamp(),
            "id": id.uuidString
        ])
    }

    func deleteMedia(_ item: UserMedia) {
        if item.type == .image {
            savedImages.removeAll { $0.id == item.id }
        } else {
            savedSounds.removeAll { $0.id == item.id }
        }

        self.saveToDisk()

        let fileURL = url(for: item)
        try? FileManager.default.removeItem(at: fileURL)

        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()

        db.collection("users").document(userId).collection("media").document(item.id.uuidString).delete()
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: metadataURL),
              let decoded = try? JSONDecoder().decode([UserMedia].self, from: data) else { return }

        DispatchQueue.main.async {
            self.savedImages = decoded.filter { $0.type == .image }
            self.savedSounds = decoded.filter { $0.type == .sound }
        }
    }

    private func saveToDisk() {
        let allMedia = savedImages + savedSounds
        if let encoded = try? JSONEncoder().encode(allMedia) {
            try? encoded.write(to: metadataURL)
        }
    }

    func clearData() {
        DispatchQueue.main.async {
            self.savedImages = []
            self.savedSounds = []

            try? FileManager.default.removeItem(at: self.metadataURL)

            print("Lokale Daten wurden geleert. Datenbank bleibt unberührt.")
        }
    }

    func url(for media: UserMedia) -> URL {
        if let localURL = media.getURL(for: currentUserID),
           FileManager.default.fileExists(atPath: localURL.path) {
            return localURL
        }

        if media.fileName.hasPrefix("http") {
            return URL(string: media.fileName) ?? URL(string: "about:blank")!
        }

        return URL(string: "about:blank")!
    }
}
struct MediaView: View { // Oder wie deine View heißt
    @StateObject var mediaManager = MediaManager()
    
    // WICHTIG: Das hier muss rein, damit das Handy weiß, welches Bild offen ist
    @State private var selectedMedia: UserMedia? = nil
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) {
                ForEach(mediaManager.savedImages) { image in
                    // Klick-Logik hinzufügen
                    Button(action: {
                        self.selectedMedia = image // Hier wird das Bild "aktiviert"
                    }) {
                        AsyncImage(url: mediaManager.url(for: image)) { img in
                            img.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Color.gray
                        }
                        .frame(width: 100, height: 100)
                        .clipped()
                    }
                }
            }
        }
        // HIER kommt die Verbindung zur neuen Detail-Datei:
        .fullScreenCover(item: $selectedMedia) { media in
            ImageDetailView(media: media, manager: mediaManager)
        }
    }
}
// Diese View sorgt für das "Raus-Swipen" und den sichtbaren X-Button
struct ImageDetailView: View {
    let media: UserMedia
    let manager: MediaManager
    @Environment(\.dismiss) var dismiss
    @State private var offset: CGSize = .zero

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
                .opacity(1.0 - Double(offset.height / 500))

            AsyncImage(url: manager.url(for: media)) { img in
                img.resizable().aspectRatio(contentMode: .fit)
            } placeholder: { ProgressView() }
            .offset(y: offset.height)
            .gesture(
                DragGesture().onChanged { self.offset = $0.translation }
                    .onEnded { _ in
                        if self.offset.height > 100 { dismiss() }
                        else { withAnimation { self.offset = .zero } }
                    }
            )

            // Button mit extra viel Abstand nach oben für echte Handys
            VStack {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 35))
                            .foregroundColor(.white)
                            .padding(20)
                            .background(Color.black.opacity(0.4).clipShape(Circle()))
                    }
                    .padding(.top, 60) // SCHIEBT DEN BUTTON INS SICHTFELD
                    .padding(.trailing, 20)
                }
                Spacer()
            }
        }
    }
}

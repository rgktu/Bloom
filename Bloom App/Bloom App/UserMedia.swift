import Foundation
import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseAuth

class MediaManager: ObservableObject {
    @Published var savedImages: [UserMedia] = []
    @Published var savedSounds: [UserMedia] = []
    
    // --- CLOUDINARY KONFIGURATION ---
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
    
    /// Lädt zuerst lokale Daten und synchronisiert dann mit der Cloud
    func loadAllMedia() {
        loadFromDisk()      // Lokale Metadaten laden
        syncWithFirestore() // Cloud Metadaten laden
    }

    // --- FIRESTORE SYNCHRONISIERUNG ---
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
                          let type = UserMedia.MediaType(rawValue: typeString) else { return nil }
                    
                    return UserMedia(fileName: url, title: title, type: type)
                }
                
                DispatchQueue.main.async {
                    self.mergeCloudMedia(cloudMedia)
                }
            }
    }

    private func mergeCloudMedia(_ cloudMedia: [UserMedia]) {
        // Wir fügen nur Medien hinzu, deren fileName (URL) wir noch nicht in der Liste haben
        for item in cloudMedia {
            if item.type == .image {
                if !savedImages.contains(where: { $0.fileName == item.fileName }) {
                    savedImages.append(item)
                }
            } else {
                if !savedSounds.contains(where: { $0.fileName == item.fileName }) {
                    savedSounds.append(item)
                }
            }
        }
    }

    // --- SPEICHERN & UPLOAD ---
    func saveMedia(url: URL, title: String, type: UserMedia.MediaType, isGuest: Bool) {
        // 1. Lokal speichern (für sofortige Verfügbarkeit offline)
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
            
            // 2. Cloud Upload (nur wenn kein Gast)
            if !isGuest {
                uploadToCloudinary(fileURL: url, title: title, type: type)
            }
        } catch {
            print("Fehler beim lokalen Speichern: \(error)")
        }
    }

    private func uploadToCloudinary(fileURL: URL, title: String, type: UserMedia.MediaType) {
        let resourceType = (type == .sound) ? "video" : "image"
        let urlString = "https://api.cloudinary.com/v1_1/\(cloudName)/\(resourceType)/upload"
        
        guard let requestUrl = URL(string: urlString) else { return }
        var request = URLRequest(url: requestUrl)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        guard let fileData = try? Data(contentsOf: fileURL) else { return }
        
        var body = Data()
        // Preset
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"upload_preset\"\r\n\r\n\(uploadPreset)\r\n".data(using: .utf8)!)
        // File
        let mimeType = (type == .sound) ? "audio/mpeg" : "image/jpeg"
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"file\"\r\nContent-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let secureURL = json["secure_url"] as? String {
                
                print("Cloudinary Upload Erfolg: \(secureURL)")
                self.saveLinkToFirestore(url: secureURL, title: title, type: type)
            }
        }.resume()
    }

    private func saveLinkToFirestore(url: String, title: String, type: UserMedia.MediaType) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        db.collection("users").document(userId).collection("media").addDocument(data: [
            "fileURL": url,
            "title": title,
            "type": type.rawValue,
            "createdAt": FieldValue.serverTimestamp()
        ])
    }
    
    // --- LÖSCHEN ---
    func deleteMedia(_ media: UserMedia) {
        // Lokal löschen (falls vorhanden)
        if let localUrl = media.getURL(for: currentUserID), !media.fileName.hasPrefix("http") {
            try? FileManager.default.removeItem(at: localUrl)
        }
        
        savedImages.removeAll { $0.id == media.id || $0.fileName == media.fileName }
        savedSounds.removeAll { $0.id == media.id || $0.fileName == media.fileName }
        saveToDisk()
        
        // Hinweis: Firestore Löschung könnte hier ergänzt werden via fileName Check
    }

    // --- DISK PERSISTENCE ---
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
    
    func url(for media: UserMedia) -> URL {
        return media.getURL(for: currentUserID) ?? URL(string: "about:blank")!
    }
}

import SwiftUI
import UniformTypeIdentifiers
import PhotosUI

struct Beruhigung: View {
    // MARK: - States
    @State private var selectedCategory = "Atem"
    @StateObject private var audioManager = AudioManager()
    
    // States für Sounds
    @State private var userSounds: [Sound] = []
    @State private var showFilePicker = false
    
    // States für Bilder
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var userImages: [UserImage] = []
    @State private var selectedFullScreenImage: Image? = nil
    
    let categories = ["Atem", "Sounds", "Bilder"]
    
    // Standard Daten
    let tracks = [
        Sound(title: "Meeresrauschen", subtitle: "Sanfte Wellen", fileName: "ocean", icon: "waveform"),
        Sound(title: "Regen", subtitle: "Beruhigend • Schlaf", fileName: "rain", icon: "cloud.rain"),
        Sound(title: "Vogelgezwitscher", subtitle: "Natur pur • Fokus", fileName: "bird", icon: "bird")
    ]
    
    var allAvailableSounds: [Sound] { userSounds + tracks }
    
    // MARK: - Main View
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 15/255, blue: 25/255).ignoresSafeArea()
            
            VStack(spacing: 0) {
                headerView
                categoryScrollView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        
                        if selectedCategory == "Atem" {
                            exerciseSection
                        } else if selectedCategory == "Sounds" {
                            soundSection
                        } else if selectedCategory == "Bilder" {
                            // MARK: BILDER SEKTION
                            PhotosPicker(selection: $selectedItems, matching: .images) {
                                HStack {
                                    Image(systemName: "photo.badge.plus")
                                    Text("Eigene Bilder hinzufügen")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.15))
                                .cornerRadius(20)
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.blue.opacity(0.3), lineWidth: 1))
                            }
                            .onChange(of: selectedItems) { oldValue, newValue in
                                loadImages(from: newValue)
                            }
                            
                            sectionTitle("Natur")
                            standardImageGrid(data: [("Wald", "leaf.fill"), ("Berge", "mountain.2.fill")])
                            
                            sectionTitle("Ruhe & Kosmos")
                            standardImageGrid(data: [("Sterne", "sparkles"), ("Mond", "moon.stars.fill")])
                            
                            if !userImages.isEmpty {
                                sectionTitle("Hinzugefügte Bilder")
                                LazyVGrid(columns: [GridItem(.flexible(), spacing: 15), GridItem(.flexible(), spacing: 15)], spacing: 15) {
                                    ForEach(userImages) { item in
                                        item.image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(minWidth: 0, maxWidth: .infinity)
                                            .frame(height: 180)
                                            .clipped()
                                            .cornerRadius(22)
                                            .onTapGesture {
                                                withAnimation(.spring()) {
                                                    selectedFullScreenImage = item.image
                                                }
                                            }
                                    }
                                }
                            }
                        }
                        
                        Color.clear.frame(height: 100)
                    }
                    .padding(.horizontal, 25)
                }
            }
            
            // MARK: VOLLBILD ANSICHT
            if let fullImage = selectedFullScreenImage {
                ZStack {
                    Color.black.ignoresSafeArea()
                    
                    fullImage
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .ignoresSafeArea()
                    
                    VStack {
                        HStack {
                            Button(action: {
                                withAnimation { selectedFullScreenImage = nil }
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(Circle().fill(Color.black.opacity(0.5)))
                            }
                            .padding(.leading, 20)
                            .padding(.top, 50)
                            Spacer()
                        }
                        Spacer()
                    }
                }
                .transition(.move(edge: .trailing))
                .zIndex(10)
            }
        }
        .navigationBarBackButtonHidden(selectedFullScreenImage != nil)
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [.mp3], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    let newSound = Sound(title: url.deletingPathExtension().lastPathComponent, subtitle: "Importiert", fileName: "", icon: "music.note", fileURL: url)
                    userSounds.append(newSound)
                }
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    // MARK: - Bilder Logik
    private func standardImageGrid(data: [(String, String)]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 15), GridItem(.flexible(), spacing: 15)], spacing: 15) {
            ForEach(0..<data.count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 180)
                    .overlay(VStack(spacing: 8) {
                        Image(systemName: data[i].1).font(.title).foregroundColor(.blue.opacity(0.6))
                        Text(data[i].0).font(.caption).foregroundColor(.white.opacity(0.4))
                    })
            }
        }
    }
    
    private func loadImages(from items: [PhotosPickerItem]) {
        for item in items {
            item.loadTransferable(type: Data.self) { result in
                if case .success(let data) = result, let data = data, let uiImage = UIImage(data: data) {
                    DispatchQueue.main.async {
                        userImages.append(UserImage(image: Image(uiImage: uiImage), category: "Eigene"))
                    }
                }
            }
        }
        selectedItems = []
    }
    
    private var headerView: some View {
        HStack {
            Text("Beruhigung").font(.system(size: 34, weight: .bold)).foregroundColor(.white)
            Spacer()
            Image(systemName: "magnifyingglass").font(.system(size: 20)).foregroundColor(.white.opacity(0.6)).padding(12).background(Color.white.opacity(0.1)).clipShape(Circle())
        }.padding(.horizontal, 25).padding(.top, 20)
    }
    
    private var categoryScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { cat in
                    CategoryButton(title: cat, isActive: selectedCategory == cat)
                        .onTapGesture { withAnimation(.spring()) { selectedCategory = cat } }
                }
            }.padding(.horizontal, 25).padding(.vertical, 25)
        }
    }
    
    private var soundSection: some View {
        VStack(spacing: 20) {
            soundPlayerCard
            Button(action: { showFilePicker = true }) {
                HStack { Image(systemName: "plus.circle.fill"); Text("Eigene MP3 hinzufügen") }
                .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding().background(Color.blue.opacity(0.12)).cornerRadius(20)
            }
            sectionTitle("Deine Playlist")
            ForEach(allAvailableSounds) { track in
                SoundRow(track: track, isPlaying: audioManager.currentSound?.id == track.id && audioManager.isPlaying)
                    .onTapGesture { audioManager.startPlayer(sound: track) }
            }
        }
    }
    
    private var exerciseSection: some View {
        VStack(spacing: 16) {
            // 1. 4-7-8 Technik
            NavigationLink(destination: BreathingSpaceView(selectedType: "4-7-8")) {
                ExerciseCard(icon: "wind", title: "4-7-8 Technik", subtitle: "Entspannung • 5 Min")
            }
            .buttonStyle(PlainButtonStyle())

            // 2. Box Breathing
            NavigationLink(destination: BreathingSpaceView(selectedType: "box")) {
                ExerciseCard(icon: "square.dashed", title: "Box Breathing", subtitle: "Fokus • 3 Min")
            }
            .buttonStyle(PlainButtonStyle())
            
            // 3. Herz-Kohärenz
            NavigationLink(destination: BreathingSpaceView(selectedType: "herz")) {
                ExerciseCard(icon: "heart.fill", title: "Herz-Kohärenz", subtitle: "Balance • 10 Min")
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    private var soundPlayerCard: some View {
        VStack(spacing: 20) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [Color.blue.opacity(0.4), Color.black.opacity(0.8)], startPoint: .top, endPoint: .bottom)).frame(height: 240)
                VStack(alignment: .leading, spacing: 4) {
                    Text(audioManager.currentSound?.title ?? "Wähle einen Sound").font(.title2.bold())
                    Text(audioManager.currentSound?.subtitle ?? "Tippe auf einen Song unten").font(.subheadline).foregroundColor(.white.opacity(0.6))
                }.padding(25)
            }.foregroundColor(.white)
            VStack(spacing: 15) {
                HStack(spacing: 50) {
                    Button(action: { audioManager.skip(direction: -1, allTracks: allAvailableSounds) }) { Image(systemName: "backward.fill") }
                    Button(action: { if audioManager.currentSound == nil { audioManager.startPlayer(sound: tracks[0]) } else { audioManager.playPause() } }) {
                        Image(systemName: audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill").font(.system(size: 70)).foregroundColor(.blue)
                    }
                    Button(action: { audioManager.skip(direction: 1, allTracks: allAvailableSounds) }) { Image(systemName: "forward.fill") }
                }.font(.title2).foregroundColor(.white.opacity(0.7))
                Slider(value: Binding(get: { audioManager.currentTime }, set: { audioManager.seek(to: $0) }), in: 0...(audioManager.duration > 0 ? audioManager.duration : 1)).accentColor(.blue)
            }.padding(.horizontal, 10)
        }.padding(20).background(RoundedRectangle(cornerRadius: 35).fill(Color.white.opacity(0.04))).overlay(RoundedRectangle(cornerRadius: 35).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }
    
    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.title3.bold()).foregroundColor(.white).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10)
    }
}

// MARK: - Hilfskomponenten
struct CategoryButton: View {
    let title: String; let isActive: Bool
    var body: some View {
        Text(title).font(.system(size: 15, weight: .semibold)).foregroundColor(isActive ? .white : .white.opacity(0.5)).padding(.horizontal, 22).padding(.vertical, 10)
            .background(Capsule().fill(isActive ? Color.blue.opacity(0.6) : Color.white.opacity(0.06)))
    }
}

struct SoundRow: View {
    let track: Sound; let isPlaying: Bool
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(Color.blue.opacity(0.1)).frame(width: 48, height: 48)
                Image(systemName: track.icon).foregroundColor(.blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(track.title).foregroundColor(.white).fontWeight(.semibold)
                Text(isPlaying ? "AKTIV" : track.subtitle).font(.system(size: 10, weight: .bold)).foregroundColor(isPlaying ? .blue : .white.opacity(0.3))
            }
            Spacer()
            if isPlaying { Image(systemName: "waveform").foregroundColor(.blue) }
            else { Image(systemName: "play.fill").font(.caption).foregroundColor(.white.opacity(0.3)) }
        }.padding(16).background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.04)))
    }
}

struct ExerciseCard: View {
    let icon: String; let title: String; let subtitle: String
    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.06)).frame(width: 65, height: 65)
                Image(systemName: icon).font(.title2).foregroundColor(.blue.opacity(0.8))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                Text(subtitle).font(.system(size: 14)).foregroundColor(.white.opacity(0.4))
            }
            Spacer()
            Circle().fill(Color.blue.opacity(0.2)).frame(width: 42, height: 42).overlay(Image(systemName: "play.fill").foregroundColor(.white).font(.system(size: 14)).offset(x: 1))
        }.padding(15).background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.04)))
    }
}

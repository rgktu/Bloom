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
    
    // States für Bilder & Galerie
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var userImages: [UserImage] = []
    
    // NEU: States für die Alben & Vollbild-Swipe
    @State private var selectedAlbum: String? = nil
    @State private var isFullScreen: Bool = false
    @State private var fullScreenIndex: Int = 0
    @State private var fullScreenImages: [Image] = []
    
    // Hilfs-States für flüssiges Spulen
    @State private var isDraggingSlider = false
    @State private var dragTime: Double = 0
    
    let categories = ["Atem", "Sounds", "Bilder"]
    
    let tracks = [
        Sound(title: "Meeresrauschen", subtitle: "Sanfte Wellen", fileName: "ocean", icon: "waveform"),
        Sound(title: "Regen", subtitle: "Beruhigend • Schlaf", fileName: "rain", icon: "cloud.rain"),
        Sound(title: "Vogelgezwitscher", subtitle: "Natur pur • Fokus", fileName: "bird", icon: "bird"),
        Sound(title: "Lagerfeuer", subtitle: "Wald • Knistern", fileName: "fire", icon: "flame.fill"),
        Sound(title: "Glockenspiel", subtitle: "Bambus • Meditation", fileName: "chimes", icon: "bell.fill")
    ]
    
    var allAvailableSounds: [Sound] { userSounds + tracks }
    
    // MARK: - Main View
    var body: some View {
        ZStack(alignment: .bottom) {
            Color(red: 10/255, green: 15/255, blue: 25/255).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header und Kategorien nur anzeigen, wenn KEIN Album ausgewählt ist
                if selectedAlbum == nil {
                    headerView
                    categoryScrollView
                }
                
                // Haupt-ScrollView: Erlaubt das Scrollen durch alle Inhalte (auch viele Bilder)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        if selectedCategory == "Atem" {
                            exerciseSection
                        } else if selectedCategory == "Sounds" {
                            soundSection
                        } else if selectedCategory == "Bilder" {
                            bilderSection
                        }
                        
                        Color.clear.frame(height: audioManager.currentSound != nil ? 180 : 60)
                    }
                    .padding(.horizontal, 25)
                    // Etwas Abstand oben, falls wir direkt im Album sind
                    .padding(.top, selectedAlbum != nil ? 20 : 0)
                }
            }
            
            // MARK: SMOOTH MINI PLAYER
            if audioManager.currentSound != nil {
                smoothMiniPlayer
            }
            
            // MARK: VOLLBILD ANSICHT
            if isFullScreen {
                fullScreenImageView()
            }
        }
        // Versteckt den System-Zurück-Button auch, wenn ein Album geöffnet ist
        .navigationBarBackButtonHidden(isFullScreen || selectedAlbum != nil)
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [.mp3], allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let url = urls.first {
                let newSound = Sound(title: url.deletingPathExtension().lastPathComponent, subtitle: "Importiert", fileName: "", icon: "music.note", fileURL: url)
                userSounds.append(newSound)
            }
        }
    }
    
    // MARK: - Smooth Player View
    private var smoothMiniPlayer: some View {
        VStack(spacing: 0) {
            // 1. OBEN: Infos und Steuerung
            HStack(spacing: 15) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: [.blue.opacity(0.3), .blue.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: audioManager.currentSound?.icon ?? "music.note")
                        .foregroundColor(.blue)
                        .font(.system(size: 22))
                }
                .frame(width: 52, height: 52)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(audioManager.currentSound?.title ?? "")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(audioManager.currentSound?.subtitle ?? "")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.5))
                        .lineLimit(1)
                }
                
                Spacer()
                
                HStack(spacing: 22) {
                    Button(action: {
                        audioManager.currentTime = 0
                        audioManager.skip(direction: -1, allTracks: allAvailableSounds)
                    }) {
                        Image(systemName: "backward.fill")
                    }
                    
                    Button(action: { audioManager.playPause() }) {
                        Image(systemName: audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 44))
                            .symbolRenderingMode(.hierarchical)
                    }
                    
                    Button(action: {
                        audioManager.currentTime = 0
                        audioManager.skip(direction: 1, allTracks: allAvailableSounds)
                    }) {
                        Image(systemName: "forward.fill")
                    }
                }
                .foregroundColor(.white)
                .font(.system(size: 20))
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            // 2. UNTEN: Smooth Timeline
            VStack(spacing: 6) {
                Slider(value: Binding(
                    get: { isDraggingSlider ? dragTime : audioManager.currentTime },
                    set: { dragTime = $0 }
                ), in: 0...(audioManager.duration > 0 ? audioManager.duration : 1),
                onEditingChanged: { editing in
                    isDraggingSlider = editing
                    if !editing {
                        audioManager.seek(to: dragTime)
                    }
                })
                .accentColor(.blue)
                
                HStack {
                    Text(formatTime(isDraggingSlider ? dragTime : audioManager.currentTime))
                    Spacer()
                    Text(formatTime(audioManager.duration))
                }
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.3))
                .padding(.horizontal, 2)
            }
            .padding(.horizontal, 22)
            .padding(.top, 10)
            .padding(.bottom, 35)
        }
        .background(
            ZStack {
                BlurView(style: .systemUltraThinMaterialDark)
                Color(red: 20/255, green: 25/255, blue: 40/255).opacity(0.85)
            }
        )
        .mask(RoundedRectangle(cornerRadius: 35, style: .continuous))
        .padding(.horizontal, 8)
        .padding(.bottom, -20)
        .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: -5)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: audioManager.currentSound)
    }

    // MARK: - Sections & Helpers
    private var headerView: some View {
        HStack {
            Text("Beruhigung").font(.system(size: 34, weight: .bold)).foregroundColor(.white)
            Spacer()
        }.padding(.horizontal, 25).padding(.top, 20)
    }

    private var categoryScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { cat in
                    CategoryButton(title: cat, isActive: selectedCategory == cat)
                        .onTapGesture {
                            withAnimation(.spring()) {
                                selectedCategory = cat
                                selectedAlbum = nil // Setzt Album zurück, wenn man Tab wechselt
                                
                                // Schließt den Player automatisch, wenn man "Sounds" verlässt
                                if cat != "Sounds" {
                                    if audioManager.isPlaying {
                                        audioManager.playPause() // Pausiert den Sound, falls er noch läuft
                                    }
                                    audioManager.currentSound = nil // Setzt den Sound auf nil, was den Player ausblendet
                                }
                            }
                        }
                }
            }.padding(.horizontal, 25).padding(.vertical, 25)
        }
    }

    // MARK: - Atemübungen Section (HIER ERWEITERT)
    private var exerciseSection: some View {
        VStack(spacing: 16) {
            NavigationLink(destination: BreathingSpaceView(selectedType: "4-7-8")) {
                ExerciseCard(icon: "wind", title: "4-7-8 Technik", subtitle: "Entspannung • 5 Min")
            }.buttonStyle(PlainButtonStyle())
            
            NavigationLink(destination: BreathingSpaceView(selectedType: "box")) {
                ExerciseCard(icon: "square.dashed", title: "Box Breathing", subtitle: "Fokus • 3 Min")
            }.buttonStyle(PlainButtonStyle())
            
            NavigationLink(destination: BreathingSpaceView(selectedType: "herz")) {
                ExerciseCard(icon: "heart.fill", title: "Herz-Kohärenz", subtitle: "Balance • 10 Min")
            }.buttonStyle(PlainButtonStyle())
            
            NavigationLink(destination: BreathingSpaceView(selectedType: "bauch")) {
                ExerciseCard(icon: "lungs.fill", title: "Bauchatmung", subtitle: "Beruhigung • 5 Min")
            }.buttonStyle(PlainButtonStyle())
            
            NavigationLink(destination: BreathingSpaceView(selectedType: "cyclic")) {
                ExerciseCard(icon: "arrow.triangle.2.circlepath", title: "Cyclic Sighing", subtitle: "Stressabbau • 3 Min")
            }.buttonStyle(PlainButtonStyle())
            
            NavigationLink(destination: BreathingSpaceView(selectedType: "4-2-4")) {
                ExerciseCard(icon: "timer", title: "4-2-4 Atmung", subtitle: "Ruhe • 4 Min")
            }.buttonStyle(PlainButtonStyle())
            
            NavigationLink(destination: BreathingSpaceView(selectedType: "5-5")) {
                ExerciseCard(icon: "arrow.up.and.down", title: "5-5 Atmung", subtitle: "Ausgleich • 5 Min")
            }.buttonStyle(PlainButtonStyle())
        }
    }

    private var soundSection: some View {
        VStack(spacing: 15) {
            sectionTitle("Deine Playlist")
            ForEach(allAvailableSounds) { track in
                SoundRow(track: track, isPlaying: audioManager.currentSound?.id == track.id && audioManager.isPlaying)
                    .onTapGesture {
                        audioManager.currentTime = 0
                        audioManager.startPlayer(sound: track)
                    }
            }
            Button(action: { showFilePicker = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Eigene MP3 hinzufügen")
                }
                .font(.headline).foregroundColor(.white.opacity(0.8)).frame(maxWidth: .infinity).padding(.vertical, 18)
                .background(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.1), lineWidth: 1.5))
            }
        }
    }

    // MARK: - BILDER SECTION (ALBEN)
    private var bilderSection: some View {
        VStack(spacing: 20) {
            if let album = selectedAlbum {
                // 1. ANSICHT: INNERHALB EINES ALBUMS
                HStack {
                    Button(action: { withAnimation { selectedAlbum = nil } }) {
                        Image(systemName: "chevron.left")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                    Text(album).font(.title3.bold()).foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 44, height: 44) // Ausgleich für zentrierten Text
                }
                .padding(.bottom, 10)
                
                // 2-Spalten-Grid
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 15), GridItem(.flexible(), spacing: 15)], spacing: 15) {
                    if album == "Eigene" {
                        // Benutzerdefinierte Bilder anzeigen
                        ForEach(Array(userImages.enumerated()), id: \.element.id) { index, uImg in
                            uImg.image
                                .resizable()
                                .scaledToFill()
                                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 180, maxHeight: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .onTapGesture {
                                    fullScreenImages = userImages.map { $0.image }
                                    fullScreenIndex = index
                                    withAnimation(.spring()) { isFullScreen = true }
                                }
                        }
                    } else {
                        // Vorgefertigte Kategorie-Bilder anzeigen
                        let albumImages = galleryImages.filter { $0.category == album }
                        ForEach(Array(albumImages.enumerated()), id: \.element.id) { index, gImg in
                            Image(gImg.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 180, maxHeight: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .onTapGesture {
                                    fullScreenImages = albumImages.map { Image($0.imageName) }
                                    fullScreenIndex = index
                                    withAnimation(.spring()) { isFullScreen = true }
                                }
                        }
                    }
                }
                
                if album == "Eigene" {
                    PhotosPicker(selection: $selectedItems, matching: .images) {
                        Label("Bilder in 'Eigene' importieren", systemImage: "plus.circle.fill")
                            .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity)
                            .padding().background(Color.blue.opacity(0.15)).cornerRadius(20)
                    }
                    .onChange(of: selectedItems) { _, newValue in loadImages(from: newValue) }
                    .padding(.top, 10)
                }
                
            } else {
                // 2. ANSICHT: ALBEN-ÜBERSICHT
                let allAlbums = ["Wald & Moos", "Sommer & Strand", "Nacht & Sterne", "Eigene"]
                
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 15), GridItem(.flexible(), spacing: 15)], spacing: 20) {
                    ForEach(allAlbums, id: \.self) { albumName in
                        Button(action: { withAnimation(.spring()) { selectedAlbum = albumName } }) {
                            VStack(alignment: .leading, spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 22)
                                        .fill(Color.white.opacity(0.05))
                                        .frame(height: 160)
                                    
                                    // IMMER ICON BEI "EIGENE", BILDER BEI ANDEREN
                                    if albumName == "Eigene" {
                                        Image(systemName: "folder.badge.plus")
                                            .font(.system(size: 40))
                                            .foregroundColor(.blue.opacity(0.5))
                                    } else {
                                        let albumImages = galleryImages.filter { $0.category == albumName }
                                        if let firstImg = albumImages.first {
                                            Image(firstImg.imageName)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 160, maxHeight: 160)
                                                .clipShape(RoundedRectangle(cornerRadius: 22))
                                        } else {
                                            Image(systemName: "photo.on.rectangle")
                                                .font(.system(size: 40))
                                                .foregroundColor(.blue.opacity(0.5))
                                        }
                                    }
                                }
                                
                                Text(albumName)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.leading, 5)
                                
                                // BILDANZAHL DYNAMISCH
                                let imageCount = albumName == "Eigene" ? userImages.count : galleryImages.filter { $0.category == albumName }.count
                                Text("\(imageCount) Bilder")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.4))
                                    .padding(.leading, 5)
                            }
                        }
                    }
                }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.title3.bold()).foregroundColor(.white).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10)
    }

    private func formatTime(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func loadImages(from items: [PhotosPickerItem]) {
        for item in items {
            item.loadTransferable(type: Data.self) { result in
                if case .success(let data) = result, let data = data, let uiImage = UIImage(data: data) {
                    DispatchQueue.main.async { userImages.append(UserImage(image: Image(uiImage: uiImage), category: "Eigene")) }
                }
            }
        }
        selectedItems = []
    }
    
    // MARK: - VOLLBILDMODUS (MIT SWIPE)
    private func fullScreenImageView() -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // TabView mit PageTabViewStyle ermöglicht das Swipen
            TabView(selection: $fullScreenIndex) {
                ForEach(0..<fullScreenImages.count, id: \.self) { index in
                    fullScreenImages[index]
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            .ignoresSafeArea()
            
            VStack {
                HStack {
                    Button(action: { withAnimation { isFullScreen = false } }) {
                        Image(systemName: "xmark")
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
        .transition(.opacity)
        .zIndex(10)
    }
}

// MARK: - EXTERNE KOMPONENTEN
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
            Image(systemName: isPlaying ? "waveform" : "play.fill").foregroundColor(isPlaying ? .blue : .white.opacity(0.3))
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
            Image(systemName: "play.circle.fill").font(.title).foregroundColor(.blue.opacity(0.6))
        }.padding(15).background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.04)))
    }
}

struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView { UIVisualEffectView(effect: UIBlurEffect(style: style)) }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

#Preview {
    Beruhigung()
}

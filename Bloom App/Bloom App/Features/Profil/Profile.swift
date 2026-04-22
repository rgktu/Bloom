import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import Combine

struct Profil: View {
    @Binding var path: NavigationPath
    
    // NEU: Status für die Abmelde-Warnung
    @State private var showLogoutAlert = false
    
    @EnvironmentObject var manager: DiaryManager
    @EnvironmentObject var settings: UserSettings
    @EnvironmentObject var mediaManager: MediaManager
    
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    
    private var currentUserID: String {
        Auth.auth().currentUser?.uid ?? "Guest"
    }
    
    // Diese Variable sorgt dafür, dass SwiftUI das Bild immer neu lädt,
    // indem sie einen Zeitstempel an die URL anhängt.
    private var cacheBustingURL: URL? {
        guard !settings.profileImageURL.isEmpty, let url = URL(string: settings.profileImageURL) else { return nil }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        var queryItems = components?.queryItems ?? []
        
        // Verhindert, dass das alte Bild aus dem Cache geladen wird
        queryItems.removeAll(where: { $0.name == "t" })
        queryItems.append(URLQueryItem(name: "t", value: String(settings.lastImageUpdate)))
        
        components?.queryItems = queryItems
        return components?.url
    }
    
    
    var body: some View {
        ZStack {
            // Hintergrund
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    
                    // --- 1. PROFIL HEADER ---
                    // --- 1. PROFIL HEADER ---
                    VStack(spacing: 15) {
                        if let url = cacheBustingURL {
                            AsyncImage(url: url, transaction: Transaction(animation: .default)) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                case .failure(_):
                                    backupImageView
                                case .empty:
                                    ProgressView().tint(.white)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                            .id(settings.lastImageUpdate) // Zwingt die View zum Refresh
                            
                        } else {
                            backupImageView
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                        }
                        
                        Text(settings.name.isEmpty || settings.isGuest ? "Benutzer" : settings.name)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    .padding(.top, 40)
                    
                    // --- 2. SEKTION: BEI NOTFÄLLEN ---
                                        VStack(alignment: .leading, spacing: 12) {
                                            Text("BEI NOTFÄLLEN")
                                                .font(.caption).fontWeight(.bold)
                                                .foregroundColor(.white.opacity(0.5)).padding(.horizontal)
                                            
                                            VStack(spacing: 0) {
                                                NavigationLink(destination: Notfallkontakte()) {
                                                    ProfileRow(icon: "person.2.wave.2.fill", title: "Notfallkontakte", iconColor: .orange)
                                                }
                                            }
                                            .background(Color.white.opacity(0.05))
                                            .cornerRadius(20)
                                        }
                                        .padding(.horizontal)

                                        // NEU: --- SEKTION: MEINE EINTRÄGE ---
                                        VStack(alignment: .leading, spacing: 12) {
                                            Text("MEIN TAGEBUCH")
                                                .font(.caption).fontWeight(.bold)
                                                .foregroundColor(.white.opacity(0.5)).padding(.horizontal)
                                            
                                            VStack(spacing: 0) {
                                                NavigationLink(destination: BluehHistoryView()) {
                                                    ProfileRow(icon: "book.closed.fill", title: "Blüh-Einträge ansehen", iconColor: .blue)
                                                }
                                            }
                                            .background(Color.white.opacity(0.05))
                                            .cornerRadius(20)
                                        }
                                        .padding(.horizontal)
                    
                    // --- 3. SEKTION: ALLGEMEIN ---
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ALLGEMEIN")
                            .font(.caption).fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.5)).padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            NavigationLink(destination: AccountEinstellungen()) {
                                ProfileRow(icon: "person.fill", title: "Account Einstellungen", iconColor: .gray)
                            }
                            Divider().background(Color.white.opacity(0.1)).padding(.leading, 60)
                            
                            
                            NavigationLink(destination: KontaktView()) {
                                ProfileRow(icon: "envelope.fill", title: "Kontakt", iconColor: .gray)
                            }
                        }
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(20)
                    }
                    .padding(.horizontal)
                    
                    // --- 4. ABMELDEN BUTTON ---
                    Button(action: {
                        showLogoutAlert = true
                    }) {
                        Text("Abmelden")
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
        .onAppear {
            setupProfileSync()
            if mediaManager.savedImages.isEmpty && mediaManager.savedSounds.isEmpty {
                mediaManager.loadAllMedia()
            }
        }
        .alert(settings.isGuest ? "Achtung: Kein Account" : "Abmelden", isPresented: $showLogoutAlert) {
            Button("Abbrechen", role: .cancel) { }
            Button("Wirklich abmelden", role: .destructive) {
                mediaManager.clearData()
                AuthManager.shared.logout(settings: settings)
                settings.reset()
                
                manager.fetchEntriesFromFirestore()
                
                path = NavigationPath()
                isLoggedIn = false
                UserDefaults.standard.set(false, forKey: "isGuest")
            }
        } message: {
            if settings.isGuest {
                Text("Da du keinen Account hast, werden alle deine Einträge und Daten komplett gelöscht, sobald du dich abmeldest. Möchtest du wirklich fortfahren?")
            } else {
                Text("Bist du sicher, dass du dich abmelden möchtest?")
            }
        }
    }
    
    private var backupImageView: some View {
        Image(systemName: "person.crop.circle.fill")
            .resizable()
            .foregroundColor(.white.opacity(0.2))
    }
    
    private func setupProfileSync() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        db.collection("users").document(uid).addSnapshotListener { snapshot, error in
            if let data = snapshot?.data(), let urlString = data["profileImageURL"] as? String {
                DispatchQueue.main.async {
                    // Wir aktualisieren die URL und den Zeitstempel JEDES MAL,
                    // wenn Firebase eine Änderung meldet.
                    self.settings.profileImageURL = urlString
                    self.settings.lastImageUpdate = Date().timeIntervalSince1970
                }
            }
        }
    }
}
    
    
    
    
    
// MARK: - ProfileRow
struct ProfileRow: View {
    let icon: String
    let title: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 35)
            Text(title)
                .foregroundColor(.white)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.white.opacity(0.3))
        }
        .padding()
    }
}
#Preview {
    struct PreviewWrapper: View {
        @State private var path = NavigationPath()
        @StateObject private var manager = DiaryManager()
        @StateObject private var settings = UserSettings()
        @StateObject private var mediaManager = MediaManager()
        var body: some View {
            Profil(path: $path)
                .environmentObject(manager)
                .environmentObject(settings)
                .environmentObject(mediaManager)
        }
    }
    return PreviewWrapper()
}

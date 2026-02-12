import SwiftUI

struct Profil: View {
    @Binding var path: NavigationPath
    @State private var sofortHilfe = false
    
    @EnvironmentObject var settings: UserSettings
    @AppStorage("user_profile_image") private var profileImageData: Data?
    
    // Die Verbindung zur ContentView (Zentrale Steuerung)
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false

    var body: some View {
        ZStack {
            // Hintergrund
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    
                    // --- 1. PROFIL HEADER ---
                    VStack(spacing: 15) {
                        if let data = profileImageData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .frame(width: 100, height: 100)
                                .foregroundColor(.white.opacity(0.2))
                        }
                        
                        Text(settings.name.isEmpty ? "Benutzer" : settings.name)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 40)
                    
                    // --- 2. SEKTION: BEI PANIKATTACKEN ---
                    VStack(alignment: .leading, spacing: 12) {
                        Text("BEI PANIKATTACKEN")
                            .font(.caption).fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.5)).padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            NavigationLink(destination: Notfallkontakte()) {
                                ProfileRow(icon: "person.2.wave.2.fill", title: "Notfallkontakte", iconColor: .orange)
                            }
                            
                            Divider().background(Color.white.opacity(0.1)).padding(.leading, 60)
                            
                            Toggle(isOn: $sofortHilfe) {
                                Label("Sofort-Hilfe", systemImage: "bell.badge.fill").foregroundColor(.blue)
                            }
                            .padding()
                            .foregroundColor(.white)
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
                            ProfileRow(icon: "lock.fill", title: "Datenschutz", iconColor: .gray)
                        }
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(20)
                    }
                    .padding(.horizontal)
                    
                    // --- 4. ABMELDEN BUTTON (RESET LOGIK) ---
                    Button(action: {
                        // A) Daten in UserSettings komplett leeren
                        settings.name = ""
                        settings.email = ""
                        settings.passwort = ""
                        
                        // B) Profilbild-Daten löschen
                        profileImageData = nil
                        
                        // C) Navigations-Pfad leeren
                        path = NavigationPath()
                        
                        // D) Login-Status auf false -> Schickt User zur ContentView-Weiche
                        isLoggedIn = false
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
                    .padding(.bottom, 30)
                }
            }
        }
        // Versteckt die Standard-Back-Buttons, falls nötig
        .navigationBarHidden(true)
    }
}

// MARK: - Hilfs-Views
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

//
//  Profil.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//


struct Profil: View {
    @Binding var path: NavigationPath
    @State private var sofortHilfe = false
    
    // Zugriff auf die globalen Daten (Name, E-Mail etc.)
    @EnvironmentObject var settings: UserSettings
    
    // Bildspeicher bleibt bei AppStorage, da Bilder zu groß für UserSettings sind
    @AppStorage("user_profile_image") private var profileImageData: Data?

    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    
                    // MARK: - Header
                    VStack(spacing: 15) {
                        ZStack(alignment: .bottomTrailing) {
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
                        }
                        
                        // ✅ JETZT DYNAMISCH: Nutzt den Namen aus den Einstellungen
                        Text(settings.name.isEmpty ? "Gast" : settings.name)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 40)
                    
                    // ... (Restlicher Code für Notfallkontakte & Allgemein bleibt gleich)
                    // MARK: - Allgemein
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ALLGEMEIN").font(.caption).fontWeight(.bold).foregroundColor(.white.opacity(0.5)).padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            NavigationLink(destination: AccountEinstellungen()) {
                                ProfileRow(icon: "person.fill", title: "Account Einstellungen", iconColor: .gray)
                            }
                            // ... Divider und Datenschutz
                        }
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(20)
                    }
                    .padding(.horizontal)
                    
                    // Logout Button
                    Button(action: { path = NavigationPath() }) {
                        Text("Abmelden").fontWeight(.semibold).foregroundColor(.red)
                            .frame(maxWidth: .infinity).padding().background(Color.red.opacity(0.1)).cornerRadius(15)
                    }
                    .padding(.horizontal)
                    
                    Text("Bloom v2.4.0").font(.caption2).foregroundColor(.white.opacity(0.3)).padding(.bottom, 120)
                }
            }
        }
    }
}
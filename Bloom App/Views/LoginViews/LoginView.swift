import SwiftUI

struct LoginView: View {
    // MARK: - States
    @State private var email = ""
    @State private var passwort = ""
    
    @Binding var path: NavigationPath
    
    // Zugriff auf den globalen Login-Status (identisch zu RegisterView)
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @EnvironmentObject var settings: UserSettings
    
    // Validierung: Einfacher Check, ob Felder gefüllt sind
    var isFormValid: Bool {
        return email.contains("@") && passwort.count >= 6
    }
    
    var body: some View {
        ZStack {
            // Hintergrundfarbe passend zum Bloom-Look
            Color(red: 13/255, green: 22/255, blue: 38/255)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Zurück-Button (oben links)
                HStack {
                    Button(action: {
                        path.removeLast() // Geht eine Ebene zurück zum Start
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding([.horizontal, .top])
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 30) {
                        
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Willkommen zurück")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                            Text("Melde dich an, um dort weiterzumachen, wo du aufgehört hast.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.top, 20)
                        
                        // Eingabefelder
                        VStack(spacing: 20) {
                            BloomInputField(label: "E-MAIL", placeholder: "Deine E-Mail Adresse", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                            
                            VStack(alignment: .trailing, spacing: 10) {
                                BloomInputField(label: "PASSWORT", placeholder: "********", text: $passwort, isSecure: true)
                                
                                Button("Passwort vergessen?") {
                                    // Aktion hier einfügen
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding(.horizontal, 25)
                }
                
                // Button Bereich unten
                VStack(spacing: 16) {
                    Button(action: {
                        // Hier setzen wir den Status auf true -> App springt zum Home
                        isLoggedIn = true
                        
                        // Pfad leeren für sauberen Start
                        path = NavigationPath()
                    }) {
                        Text("Anmelden")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(isFormValid ? Color.blue : Color.white.opacity(0.1))
                            .cornerRadius(28)
                    }
                    .disabled(!isFormValid)
                    
                    HStack(spacing: 4) {
                        Text("Noch kein Konto?")
                            .foregroundColor(.white.opacity(0.6))
                        
                        Button(action: {
                            path.append("register")
                        }) {
                            Text("Registrieren")
                                .foregroundColor(.blue)
                                .bold()
                        }
                    }
                    .font(.system(size: 15))
                }
                .padding(.horizontal, 25)
                .padding(.bottom, 30)
                .background(Color(red: 13/255, green: 22/255, blue: 38/255))
            }
        }
        .navigationBarHidden(true)
    }
}

// Preview für Xcode
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView(path: .constant(NavigationPath()))
            .environmentObject(UserSettings())
    }
}

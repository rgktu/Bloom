import SwiftUI

struct RegisterView: View {
    // MARK: - States
    @State private var name = ""
    @State private var email = ""
    @State private var pass = ""
    @State private var confirm = ""
    @State private var agb = false
    
    @State private var errorMessage = "" // Für Firebase-Fehler
    @State private var isLoading = false // Zeigt Ladezustand an
    
    @Binding var path: NavigationPath
    
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @EnvironmentObject var settings: UserSettings
    
    // Validierung
    var isFormValid: Bool {
        let hasAtSymbol = email.contains("@")
        let passwordsMatch = !pass.isEmpty && pass == confirm
        let nameNotEmpty = !name.isEmpty
        return agb && hasAtSymbol && passwordsMatch && nameNotEmpty && !isLoading
    }
    
    var body: some View {
        ZStack {
            // Hintergrund
            Color(red: 13/255, green: 22/255, blue: 38/255)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header & Zurück-Button
                HStack {
                    Button(action: {
                        path = NavigationPath()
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
                    VStack(alignment: .leading, spacing: 25) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Account erstellen")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                            Text("Beginne deine Reise mit Bloom.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.top, 20)
                        
                        // Eingabefelder
                        VStack(spacing: 18) {
                            BloomInputField(label: "VORNAME", placeholder: "Wie heißt du?", text: $name)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                BloomInputField(label: "E-MAIL", placeholder: "mail@beispiel.de", text: $email)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                
                                if !email.isEmpty && !email.contains("@") {
                                    Text("Ungültige E-Mail Adresse")
                                        .font(.caption2)
                                        .foregroundColor(.red.opacity(0.8))
                                        .padding(.leading, 5)
                                }
                            }
                            
                            BloomInputField(label: "PASSWORT", placeholder: "********", text: $pass, isSecure: true)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                BloomInputField(label: "WIEDERHOLEN", placeholder: "********", text: $confirm, isSecure: true)
                                if !confirm.isEmpty && pass != confirm {
                                    Text("Passwörter stimmen nicht überein")
                                        .font(.caption2)
                                        .foregroundColor(.red.opacity(0.8))
                                        .padding(.leading, 5)
                                }
                            }
                        }
                        
                        // AGB Checkbox
                        Toggle(isOn: $agb) {
                            Text("Ich akzeptiere die AGB & Datenschutzbestimmungen")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .toggleStyle(CheckboxStyle())
                        
                        // Fehlermeldung Anzeige
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 25)
                }
                
                // Button Bereich
                VStack(spacing: 16) {
                    Button(action: {
                        register()
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .padding(.trailing, 10)
                            }
                            Text(isLoading ? "Wird erstellt..." : "Konto erstellen")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(isFormValid ? Color.blue : Color.white.opacity(0.1))
                        .cornerRadius(28)
                    }
                    .disabled(!isFormValid)
                    
                    HStack(spacing: 4) {
                        Text("Bereits ein Konto?")
                            .foregroundColor(.white.opacity(0.6))
                        
                        Button(action: {
                            path.append("login")
                        }) {
                            Text("Anmelden")
                                .foregroundColor(.blue)
                                .bold()
                        }
                    }
                    .font(.system(size: 15))
                }
                .padding(.horizontal, 25)
                .padding(.bottom, 20)
                .background(Color(red: 13/255, green: 22/255, blue: 38/255))
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Funktionen
    private func register() {
        errorMessage = ""
        isLoading = true
        
        AuthManager.shared.registerUser(email: email, password: pass, name: name) { success, error in
            isLoading = false
            
            if success {
                // Lokale Settings aktualisieren
                settings.name = name
                settings.email = email
                
                // Login-Status triggert den View-Wechsel zum Home
                isLoggedIn = true
                path = NavigationPath()
            } else {
                // Fehler von Firebase anzeigen
                errorMessage = error ?? "Ein unbekannter Fehler ist aufgetreten."
            }
        }
    }
}
#Preview {
    RegisterView(path: .constant(NavigationPath()))
}

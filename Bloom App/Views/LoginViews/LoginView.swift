import SwiftUI
import FirebaseAuth

struct LoginView: View {
    // MARK: - States
    @State private var email = ""
    @State private var passwort = ""
    
    @State private var errorMessage = "" // Für Firebase-Fehler
    @State private var isLoading = false // Zeigt Ladezustand an
    
    
    @Binding var path: NavigationPath
    
    // Zugriff auf den globalen Login-Status
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @EnvironmentObject var settings: UserSettings
    @EnvironmentObject var mediaManager: MediaManager // Diese Zeile hinzufügen
    
    // Validierung: Check, ob Felder gefüllt sind und nicht gerade geladen wird
    var isFormValid: Bool {
        return email.contains("@") && passwort.count >= 6 && !isLoading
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
                        if !path.isEmpty {
                            path.removeLast()
                        }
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
                                    path.append("forgotPassword") // Stellt sicher, dass "forgotPassword" in deinem NavigationStack registriert ist
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                        }
                        
                        // Fehlermeldung Anzeige
                        if !errorMessage.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(errorMessage)
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 255/255, green: 80/255, blue: 80/255))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 25)
                }
                
                // Button Bereich unten
                VStack(spacing: 16) {
                    Button(action: {
                        login()
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .padding(.trailing, 10)
                            }
                            Text(isLoading ? "Anmeldung..." : "Anmelden")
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
    // MARK: - Login Logik
    private func login() {
        withAnimation { errorMessage = "" }
        isLoading = true
        
        AuthManager.shared.loginUser(email: email, password: passwort) { success, error in
            if success {
                // Nutzer-ID sicher abrufen
                guard let uid = AuthManager.shared.currentUser?.uid else {
                    self.isLoading = false
                    self.isLoggedIn = true
                    self.path = NavigationPath()
                    return
                }

                // Alle Daten laden (Name, Profilbild-URL, Sounds etc.)
                AuthManager.shared.fetchFullUserData(uid: uid) { userData in
                    DispatchQueue.main.async {
                        // ... innerhalb von AuthManager.shared.fetchFullUserData ...
                        if let data = userData {
                            settings.name = data["name"] as? String ?? "Benutzer"
                            settings.email = email
                            settings.profileImageURL = data["profileImageURL"] as? String ?? ""
                            
                            // JETZT AKTIVIEREN:
                            mediaManager.loadAllMedia()
                        }

                        self.isLoading = false
                        self.isLoggedIn = true // Erst hier umschalten, wenn Daten da sind
                        self.path = NavigationPath() // Navigation zurücksetzen
                    }
                }
            } else {
                // Fehlerbehandlung
                DispatchQueue.main.async {
                    self.isLoading = false
                    
                    // Unterstützt sowohl Error als auch String als Fehlertyp
                    let message: String? = {
                        if let err = error as? Error { return err.localizedDescription }
                        if let str = error as? String { return str }
                        return nil
                    }()
                    
                    if let nsError = message?.lowercased() {
                        if nsError.contains("password") ||
                            nsError.contains("user-not-found") ||
                            nsError.contains("invalid-credential") ||
                            nsError.contains("wrong-password") {
                            errorMessage = "E-Mail oder Passwort ist nicht korrekt."
                        } else if nsError.contains("network") {
                            errorMessage = "Keine Internetverbindung verfügbar."
                        } else if nsError.contains("too-many-requests") {
                            errorMessage = "Zu viele Versuche. Bitte warte kurz."
                        } else {
                            errorMessage = "Login fehlgeschlagen. Bitte prüfe deine Eingaben."
                        }
                    } else {
                        errorMessage = "Ein unbekannter Fehler ist aufgetreten."
                    }
                }
            }
        }
    }
    // Preview für Xcode
    struct LoginView_Previews: PreviewProvider {
        static var previews: some View {
            LoginView(path: .constant(NavigationPath()))
                .environmentObject(UserSettings())
        }
    }
}


import SwiftUI
import FirebaseAuth

struct LoginView: View {

    @State private var email = ""
    @State private var passwort = ""
    
    @State private var errorMessage = ""
    @State private var isLoading = false
    
    
    @Binding var path: NavigationPath
    

    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @EnvironmentObject var settings: UserSettings
    @EnvironmentObject var mediaManager: MediaManager
    

    var isFormValid: Bool {
        return email.contains("@") && passwort.count >= 6 && !isLoading
    }
    
    var body: some View {
        ZStack {

            Color(red: 13/255, green: 22/255, blue: 38/255)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {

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
                        

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Willkommen zurück")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                            Text("Melde dich an, um dort weiterzumachen, wo du aufgehört hast.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.top, 20)
                        

                        VStack(spacing: 20) {
                            BloomInputField(label: "E-MAIL", placeholder: "Deine E-Mail Adresse", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                            
                            VStack(alignment: .trailing, spacing: 10) {
                                BloomInputField(label: "PASSWORT", placeholder: "********", text: $passwort, isSecure: true)
                                
                                Button("Passwort vergessen?") {
                                    path.append("forgotPassword")
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                        }
                        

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

    private func login() {
        withAnimation { errorMessage = "" }
        isLoading = true
        
        AuthManager.shared.loginUser(email: email, password: passwort) { success, error in
            if success {

                guard let uid = AuthManager.shared.currentUser?.uid else {
                    self.isLoading = false
                    self.isLoggedIn = true
                    self.path = NavigationPath()
                    return
                }


                AuthManager.shared.fetchFullUserData(uid: uid) { userData in
                    DispatchQueue.main.async {
                      
                        if let data = userData {
                            settings.name = data["name"] as? String ?? "Benutzer"
                            settings.email = email
                            settings.profileImageURL = data["profileImageURL"] as? String ?? ""
                            

                            mediaManager.loadAllMedia()
                        }

                        self.isLoading = false
                        self.isLoggedIn = true
                        self.path = NavigationPath()
                    }
                }
            } else {
              
                DispatchQueue.main.async {
                    self.isLoading = false
                    
                   
                    let message: String? = {
                        if let err = error as? Error {
                            return err.localizedDescription
                        }
                        return error   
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
    
    struct LoginView_Previews: PreviewProvider {
        static var previews: some View {
            LoginView(path: .constant(NavigationPath()))
                .environmentObject(UserSettings())
        }
    }
}


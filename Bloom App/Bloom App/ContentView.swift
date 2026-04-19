import SwiftUI
import FirebaseAuth

struct ContentView: View {
    
    @State private var animateGradient = false
    @State private var path = NavigationPath()
    @State private var showGuestAlert = false
    
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @EnvironmentObject var settings: UserSettings
    @EnvironmentObject var manager: DiaryManager
    
    
    var body: some View {
        Group {
            if isLoggedIn {
                NavigationStack(path: $path) {
                    Homescreen(path: $path)
                }
            } else {
                loginFlow
            }
        }
        .onAppear {
            loadUserDataIfAuthenticated()
        }
        .animation(.easeInOut(duration: 0.5), value: isLoggedIn)
    }
    
   
    private var loginFlow: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Hintergrund
                LinearGradient(
                    colors: [
                        Color(red: 10/255, green: 20/255, blue: 40/255),
                        Color(red: 20/255, green: 40/255, blue: 80/255),
                        Color(red: 15/255, green: 30/255, blue: 60/255)
                    ],
                    startPoint: animateGradient ? .topLeading : .bottomLeading,
                    endPoint: animateGradient ? .bottomTrailing : .topTrailing
                )
                .ignoresSafeArea()
                .onAppear {
                    withAnimation(.linear(duration: 5.0).repeatForever(autoreverses: true)) {
                        animateGradient.toggle()
                    }
                }
                
                VStack(spacing: 0) {
                    // Skip Button
                    HStack {
                        Spacer()
                        Button("Überspringen") {
                            showGuestAlert = true
                        }
                        .foregroundColor(.white.opacity(0.6))
                        .font(.system(size: 16))
                        .alert("Ohne Account fortfahren?", isPresented: $showGuestAlert) {
                            Button("Abbrechen", role: .cancel) { }
                            Button("Verstanden & Weiter") {
                                // 1. Markiere den User als Gast
                                UserDefaults.standard.set(true, forKey: "isGuest")
                                
                                // 2. Bereite den Manager vor (Daten leeren & Lokales laden)
                                manager.switchToGuestMode()
                                
                                // 3. UI-Wechsel mit kleiner Verzögerung für sauberen Übergang
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation {
                                        isLoggedIn = true
                                    }
                                }
                            }
                        } message: {
                            Text("Deine Daten werden nur lokal gespeichert und gehen verloren, wenn du die App löschst.")
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 5)
                    
                    Spacer(minLength: 10)
                    
                    // Logo Bereich
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            Image("bloom")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 250, height: 250)
                                .padding(.trailing, -50)
                            
                            Text("Bloom")
                                .font(.system(size: 75, weight: .bold))
                                .foregroundColor(.white)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .padding(.leading, -75)
                        
                        Text("wachse über dich hinaus")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.top, -40)
                    }
                    
                    Spacer(minLength: 20)
                    
                    // Buttons
                    VStack(spacing: 14) {
                        Button(action: { path.append("login") }) {
                            Text("Kostenlos anmelden")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color.blue)
                                .cornerRadius(27)
                        }
                        
                        Button(action: { path.append("register") }) {
                            Text("Registrieren")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 27)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.bottom, 90)
                        .padding(.vertical, 8)
                        
                        HStack(spacing: 40) {
                            Button(action: {}) {
                                
                            }
                            
                        }
                        .foregroundColor(.white)
                    }
                    .padding(.horizontal, 35)
                    
                    Spacer(minLength: 120)
                }
            }
            .navigationDestination(for: String.self) { viewName in
                switch viewName {
                case "login": LoginView(path: $path)
                case "register": RegisterView(path: $path)
                case "forgotPassword": ForgotPasswordView(path: $path)
                default: EmptyView()
                }
            }
        }
    }
    
    // MARK: - Helper Functions (Muss AUẞERHALB von body stehen)
    private func loadUserDataIfAuthenticated() {
        if let user = Auth.auth().currentUser {
            AuthManager.shared.fetchFullUserData(uid: user.uid) { data in
                if let data = data {
                    DispatchQueue.main.async {
                        settings.name = data["name"] as? String ?? "Benutzer"
                        settings.profileImageURL = data["profileImageURL"] as? String ?? ""
                    }
                }
            }
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(UserSettings())
        .environmentObject(DiaryManager())
}

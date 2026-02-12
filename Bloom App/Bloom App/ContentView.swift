import SwiftUI

struct ContentView: View {
    // MARK: - States & Settings
    @State private var animateGradient = false
    @State private var path = NavigationPath()
    
    // Dieser Schalter steuert, ob Login oder Home angezeigt wird
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    
    @EnvironmentObject var settings: UserSettings
    
    var body: some View {
        Group {
            if isLoggedIn {
                // ZEIGE HOMESCREEN, WENN EINGELOGGT
                NavigationStack(path: $path) {
                    Homescreen(path: $path)
                }
            } else {
                // ZEIGE START-DESIGN, WENN NICHT EINGELOGGT
                loginFlow
            }
        }
        // Sorgt für einen sanften Übergang beim Wechseln der Ansichten
        .animation(.easeInOut(duration: 0.5), value: isLoggedIn)
    }
    
    // MARK: - Login Flow Design
    private var loginFlow: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Hintergrund-Ebene mit Animation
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
                            // FIX: Setzt den Status auf eingeloggt, ContentView springt sofort zum Home
                            isLoggedIn = true
                        }
                        .foregroundColor(.white.opacity(0.6))
                        .font(.system(size: 16))
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 5)
                    
                    Spacer(minLength: 10)
                    
                    // Logo Bereich
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            Image("bloom") // Stelle sicher, dass das Bild in Assets ist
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
                            .padding(.leading, -20)
                    }
                    
                    Spacer(minLength: 20)
                    
                    // Button Bereich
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
                        
                        // "Oder" Trenner
                        HStack(spacing: 15) {
                            Rectangle().frame(height: 0.5).foregroundColor(.white.opacity(0.3))
                            Text("Oder").font(.footnote).foregroundColor(.white.opacity(0.6))
                            Rectangle().frame(height: 0.5).foregroundColor(.white.opacity(0.3))
                        }
                        .padding(.vertical, 8)
                        
                        // Social Login Icons
                        HStack(spacing: 40) {
                            Button(action: {}) {
                                Image(systemName: "g.circle.fill")
                                    .resizable()
                                    .frame(width: 34, height: 34)
                                    .foregroundColor(.white)
                            }
                            
                            Button(action: {}) {
                                Image(systemName: "applelogo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 30, height: 30)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.horizontal, 35)
                    
                    Spacer(minLength: 120)
                }
            }
            // Navigations-Ziele innerhalb des Login-Flows
            .navigationDestination(for: String.self) { viewName in
                if viewName == "login" {
                    LoginView(path: $path)
                } else if viewName == "register" {
                    RegisterView(path: $path)
                }
            }
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(UserSettings())
    }
}

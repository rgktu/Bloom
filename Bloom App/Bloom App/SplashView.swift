import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            // Nach der Animation wird die Haupt-App geladen
            ContentView()
        } else {
            ZStack {
                // 1. Hintergrund (Nur einmal, füllt den ganzen Bildschirm)
                LinearGradient(
                    colors: [
                        Color(red: 10/255, green: 20/255, blue: 40/255),
                        Color(red: 20/255, green: 40/255, blue: 80/255),
                        Color(red: 15/255, green: 30/255, blue: 60/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // 2. Logo und Text Bereich
                VStack {
                    Spacer()
                    
                    VStack(spacing: -110) { // Perfekter Abstand zwischen Blume und Text
                        Image("bloom") // WICHTIG: Muss in den Assets "bloom" heißen
                            .resizable()
                            .scaledToFit()
                            .frame(width: 450, height: 450)
                        
                        Text("Bloom")
                            .font(.system(size: 65, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(size)
                    .opacity(opacity)
                    
                    Spacer()
                    Spacer()
                        Spacer()
                    
                    
                }
            }
            .onAppear {
                // Startet die Logo-Animation (Größe & Sichtbarkeit)
                withAnimation(.easeIn(duration: 1.2)) {
                    self.size = 1.0
                    self.opacity = 1.0
                }
                
                // Wechselt nach 2.5 Sekunden zum Homescreen/Login
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}

// Preview Bereich für den Xcode Simulator rechts
#Preview {
    SplashView()
        .environmentObject(UserSettings())
        .environmentObject(DiaryManager())
        .environmentObject(MediaManager())
}

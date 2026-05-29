import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            ContentView()
        } else {
            ZStack {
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
                
                VStack {
                    Spacer()
                    
                    VStack(spacing: -110) {
                        Image("bloom")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 450, height: 450)
                        
                        VStack(spacing: 8) {
                            Text("Bloom")
                                .font(.system(size: 65, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("wachse über dich hinaus")
                                .font(.system(size: 18, weight: .medium, design: .serif))
                                .foregroundColor(.white.opacity(0.8))
                                .italic()
                        }
                    }
                    .scaleEffect(size)
                    .opacity(opacity)
                    
                    Spacer()
                    Spacer()
                    Spacer()
                }
            }
            .onAppear {
                withAnimation(.easeIn(duration: 1.2)) {
                    self.size = 1.0
                    self.opacity = 1.0
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashView()
        .environmentObject(UserSettings())
        .environmentObject(DiaryManager())
        .environmentObject(MediaManager())
}

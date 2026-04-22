import SwiftUI

// MARK: - DIARY SELECTION VIEW
struct DiarySelectionView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var path: NavigationPath
    
    var body: some View {
        ZStack {
            // Hintergrund (Passend zum Homescreen)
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
            
            VStack(spacing: 0) {
                Text("Was für ein Tagebuch?")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                
                Spacer()
                
                // Zwei 3D-Buttons nebeneinander
                HStack(spacing: 25) {
                    // 1. BLÜHTAGEBUCH
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        path.append("Bluehtagebuch")
                    }) {
                        SmallCircleSelection(
                            title: "BLÜH-",
                            subtitle: "TAGEBUCH",
                            icon: "leaf.fill",
                            glowColor: .blue
                        )
                    }
                    .buttonStyle(DiaryButtonStyle())
                    
                    // 2. NACHKLANG
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        path.append("Nachklang")
                    }) {
                        SmallCircleSelection(
                            title: "NACH-",
                            subtitle: "KLANG",
                            icon: "waveform.path",
                            glowColor: .blue
                        )
                    }
                    .buttonStyle(DiaryButtonStyle())
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Text("Abbrechen")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 18, weight: .medium))
                        .padding(.vertical, 10)
                        .padding(.horizontal, 30)
                        .background(Capsule().stroke(Color.white.opacity(0.1), lineWidth: 1))
                }
                .padding(.bottom, 50)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - ÜBERARBEITETE 3D KOMPONENTE (Small Version)
struct SmallCircleSelection: View {
    let title: String
    let subtitle: String
    let icon: String
    let glowColor: Color
    
    @State private var isPulsing = false
    
    var body: some View {
        ZStack {
            // Aura Animation (wie beim Main Button)
            Circle()
                .stroke(glowColor.opacity(0.3), lineWidth: 2)
                .frame(width: 165, height: 165)
                .scaleEffect(isPulsing ? 1.12 : 1.0)
                .opacity(isPulsing ? 0 : 0.5)
            
            // Hintergrund Glow
            Circle()
                .fill(glowColor.opacity(0.12))
                .frame(width: 180, height: 180)
                .blur(radius: 15)
            
            // Button Körper mit Gradient & Shadow
            Circle()
                .fill(LinearGradient(
                    colors: [
                        Color(red: 45/255, green: 90/255, blue: 200/255),
                        Color(red: 15/255, green: 30/255, blue: 80/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 150, height: 150)
                .shadow(color: .black.opacity(0.4), radius: 12, x: 0, y: 8)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.4), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.2
                        )
                        .offset(y: 1).padding(1)
                )
            
            // Content
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 38, weight: .light))
                    .foregroundStyle(.white)
                    .shadow(color: glowColor.opacity(0.6), radius: 8)
                
                VStack(spacing: 0) {
                    Text(title)
                        .font(.system(size: 12, weight: .black))
                        .tracking(2)
                        .opacity(0.7)
                    Text(subtitle)
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: false)) {
                isPulsing = true
            }
        }
    }
}

// --- Homescreen Code bleibt wie zuvor, nutzt aber jetzt diese Styles ---

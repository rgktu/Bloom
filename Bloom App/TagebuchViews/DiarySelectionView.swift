import SwiftUI

struct DiarySelectionView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var path: NavigationPath
    
    var body: some View {
        ZStack {
            // Hintergrund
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
            
            VStack(spacing: 50) {
                Text("Was für ein Tagebuch?")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 40)
                
                Spacer()
                
                // Zwei Kreise nebeneinander
                HStack(spacing: 20) {
                    // 1. BLÜHTAGEBUCH (Navigiert zur BluehtagebuchView)
                    Button(action: {
                        path.append("Bluehtagebuch")
                    }) {
                        SmallCircleSelection(
                            title: "Blüh-",
                            subtitle: "tagebuch",
                            icon: "leaf.fill",
                            glowColor: .green
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // 2. NACHKLANG (Navigiert zur NachklangView)
                    Button(action: {
                        path.append("Nachklang")
                    }) {
                        SmallCircleSelection(
                            title: "Nach-",
                            subtitle: "klang",
                            icon: "waveform.path",
                            glowColor: .blue
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 10)
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Text("Abbrechen")
                        .foregroundColor(.white.opacity(0.5))
                        .font(.system(size: 18))
                }
                .padding(.bottom, 50)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Kleiner Button-Komponente
struct SmallCircleSelection: View {
    let title: String
    let subtitle: String
    let icon: String
    let glowColor: Color
    
    var body: some View {
        ZStack {
            Circle()
                .fill(glowColor.opacity(0.15))
                .frame(width: 170, height: 170)
                .blur(radius: 15)
            
            Circle()
                .fill(LinearGradient(
                    colors: [
                        Color(red: 35/255, green: 75/255, blue: 155/255),
                        Color(red: 20/255, green: 45/255, blue: 100/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 155, height: 155)
                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                .shadow(color: .black.opacity(0.4), radius: 15, x: 0, y: 10)
            
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundStyle(.white)
                
                VStack(spacing: 0) {
                    Text(title)
                    Text(subtitle)
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            }
        }
    }
}

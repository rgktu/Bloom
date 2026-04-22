import SwiftUI
struct OnboardingView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        TabView {
            OnboardingStep(
                image: "book.closed.fill",
                title: "Dein Tagebuch",
                desc: "Halte deine Gedanken fest und beobachte deine Stimmung und Aktionen über die Zeit."
            )
            
            OnboardingStep(
                image: "wind",
                title: "Atemübungen",
                desc: "Finde in stressigen Momenten Ruhe mit geführten Atemtechniken."
            )
            
            OnboardingStep(
                image: "figure.run",
                title: "Bewegungsübungen",
                desc: "Finde in stressigen Momenten Ruhe mit geführten Bewegungsübungen."
            )
            
            OnboardingStep(
                image: "heart.text.square.fill",
                title: "Sicherheit",
                desc: "Hinterlege Kontakte, die dir im Notfall schnell zur Seite stehen."
            )
            
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("Alles bereit!")
                    .font(.largeTitle).bold()
                
                Button("Jetzt starten") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .tabViewStyle(.page) // Das erzeugt die Punkte unten zum Wischen
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

struct OnboardingStep: View {
    let image: String
    let title: String
    let desc: String
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: image)
                .font(.system(size: 100))
                .foregroundColor(.blue)
            Text(title).font(.title).bold()
            Text(desc).multilineTextAlignment(.center).padding(.horizontal, 40)
        }
    }
}
#Preview{
    OnboardingView()
}

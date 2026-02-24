import SwiftUI

struct SessionStep {
    let text: String
    let duration: Int
}

struct MovementSessionView: View { // Dieser Name MUSS exakt so hier stehen
    let exerciseTitle: String
    @Environment(\.dismiss) var dismiss
    
    @State private var timeRemaining: Int
    @State private var isPaused = false
    @State private var currentStepIndex = 0
    @State private var stepTimeElapsed = 0
    
    let steps = [
        SessionStep(text: "Komm zur Ruhe. Atme tief ein und aus.", duration: 8),
        SessionStep(text: "Balle deine Fäuste so fest du kannst... halten...", duration: 7),
        SessionStep(text: "Und jetzt: Lass schlagartig locker.", duration: 10),
        SessionStep(text: "Zieh deine Schultern hoch zu den Ohren... halten...", duration: 7),
        SessionStep(text: "Lass die Schultern fallen. Alles wird locker.", duration: 10),
        SessionStep(text: "Du hast es geschafft. Entspanne dich.", duration: 12)
    ]
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(exerciseTitle: String) {
        self.exerciseTitle = exerciseTitle
        let total = [8, 7, 10, 7, 10, 12].reduce(0, +)
        _timeRemaining = State(initialValue: total)
    }

    var body: some View {
        ZStack {
            Color(red: 10/255, green: 15/255, blue: 25/255).ignoresSafeArea()
            
            VStack(spacing: 30) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                    Text(exerciseTitle).font(.headline).foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 44)
                }
                .padding(.horizontal)

                Spacer()

                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.05), lineWidth: 8)
                        .frame(width: 240, height: 240)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(timeRemaining) / 54.0)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 240, height: 240)
                        .rotationEffect(.degrees(-90))
                    
                    Image(systemName: "figure.mindful.movement")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                }

                Text(steps[currentStepIndex].text)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .frame(height: 100)

                Spacer()

                VStack(spacing: 20) {
                    Text("\(timeRemaining)s")
                        .font(.system(size: 40, weight: .light, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))

                    Button(action: { isPaused.toggle() }) {
                        Image(systemName: isPaused ? "play.fill" : "pause.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Circle().fill(Color.blue))
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onReceive(timer) { _ in
            if !isPaused && timeRemaining > 0 {
                timeRemaining -= 1
                stepTimeElapsed += 1
                if stepTimeElapsed >= steps[currentStepIndex].duration {
                    if currentStepIndex < steps.count - 1 {
                        withAnimation {
                            currentStepIndex += 1
                            stepTimeElapsed = 0
                        }
                    }
                }
            }
        }
    }
}

import SwiftUI

// MARK: - Modell für eine einzelne Übungs-Anweisung
struct ExerciseStep {
    let text: String
    let duration: Int // wie lange dieser Schritt dauert
}

struct MovementExecutionView: View {
    let exerciseTitle: String
    @Environment(\.dismiss) var dismiss
    
    // MARK: - States
    @State private var timeRemaining: Int
    @State private var isPaused = false
    @State private var currentStepIndex = 0
    @State private var stepTimeElapsed = 0
    
    // Beispiel-Schritte für "Progressive Muskelentspannung"
    // Du kannst diese Liste später je nach 'exerciseTitle' variieren
    let steps = [
        ExerciseStep(text: "Komm zur Ruhe. Atme tief ein und aus.", duration: 10),
        ExerciseStep(text: "Balle deine Fäuste so fest du kannst... halten...", duration: 7),
        ExerciseStep(text: "Und jetzt: Lass schlagartig locker. Spüre die Entspannung.", duration: 10),
        ExerciseStep(text: "Zieh deine Schultern hoch zu den Ohren... halten...", duration: 7),
        ExerciseStep(text: "Lass die Schultern fallen. Alles wird schwer.", duration: 10),
        ExerciseStep(text: "Kneife die Augen fest zusammen... halten...", duration: 7),
        ExerciseStep(text: "Lass dein Gesicht ganz weich werden.", duration: 10),
        ExerciseStep(text: "Du hast es geschafft. Bleib noch einen Moment liegen.", duration: 15)
    ]
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(exerciseTitle: String) {
        self.exerciseTitle = exerciseTitle
        // Wir berechnen die Gesamtzeit basierend auf der Summe der Schritte
        let total = [
            ExerciseStep(text: "Komm zur Ruhe. Atme tief ein und aus.", duration: 10),
            ExerciseStep(text: "Balle deine Fäuste so fest du kannst... halten...", duration: 7),
            ExerciseStep(text: "Und jetzt: Lass schlagartig locker. Spüre die Entspannung.", duration: 10),
            ExerciseStep(text: "Zieh deine Schultern hoch zu den Ohren... halten...", duration: 7),
            ExerciseStep(text: "Lass die Schultern fallen. Alles wird schwer.", duration: 10),
            ExerciseStep(text: "Kneife die Augen fest zusammen... halten...", duration: 7),
            ExerciseStep(text: "Lass dein Gesicht ganz weich werden.", duration: 10),
            ExerciseStep(text: "Du hast es geschafft. Bleib noch einen Moment liegen.", duration: 15)
        ].map { $0.duration }.reduce(0, +)
        
        _timeRemaining = State(initialValue: total)
    }

    var body: some View {
        ZStack {
            // Hintergrund-Design
            Color(red: 10/255, green: 15/255, blue: 25/255).ignoresSafeArea()
            
            // Subtiles Hintergrund-Licht
            Circle()
                .fill(Color.blue.opacity(0.1))
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(y: -100)
            
            VStack(spacing: 0) {
                // MARK: - Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(12)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                    Text(exerciseTitle)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    // Unsichtbarer Platzhalter für perfekte Zentrierung
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                Spacer()

                // MARK: - Fortschritts-Anzeige (Visuell)
                ZStack {
                    // Äußerer Ring (Hintergrund)
                    Circle()
                        .stroke(Color.white.opacity(0.05), lineWidth: 8)
                        .frame(width: 260, height: 260)
                    
                    // Fortschritts-Ring
                    Circle()
                        .trim(from: 0, to: CGFloat(timeRemaining) / CGFloat(steps.map({$0.duration}).reduce(0, +)))
                        .stroke(
                            LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 260, height: 260)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: timeRemaining)
                    
                    // Zentrales Icon
                    Image(systemName: "figure.mindful.movement")
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                        .shadow(color: .blue.opacity(0.5), radius: 20)
                        .scaleEffect(isPaused ? 1.0 : 1.05)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isPaused)
                }

                Spacer()

                // MARK: - Anweisungen
                VStack(spacing: 15) {
                    Text(steps[currentStepIndex].text)
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .frame(height: 120)
                        .id(currentStepIndex) // Erwingt Animation bei Textwechsel
                        .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .bottom)),
                                              removal: .opacity.combined(with: .move(edge: .top))))
                    
                    Text("Nächster Schritt in \(steps[currentStepIndex].duration - stepTimeElapsed)s")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                        .textCase(.uppercase)
                        .tracking(1.5)
                }

                Spacer()

                // MARK: - Zeit & Controls
                VStack(spacing: 30) {
                    Text(timeString(timeRemaining))
                        .font(.system(size: 54, weight: .thin, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))

                    Button(action: {
                        withAnimation(.spring()) {
                            isPaused.toggle()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(isPaused ? Color.blue : Color.white.opacity(0.1))
                                .frame(width: 90, height: 90)
                            
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                        }
                        .shadow(color: isPaused ? .blue.opacity(0.4) : .clear, radius: 15)
                    }
                }
                .padding(.bottom, 60)
            }
        }
        .onReceive(timer) { _ in
            updateLogic()
        }
    }

    // MARK: - Hilfsfunktionen
    private func updateLogic() {
        guard !isPaused && timeRemaining > 0 else { return }
        
        timeRemaining -= 1
        stepTimeElapsed += 1
        
        // Prüfen, ob der aktuelle Schritt vorbei ist
        if stepTimeElapsed >= steps[currentStepIndex].duration {
            if currentStepIndex < steps.count - 1 {
                withAnimation(.easeInOut) {
                    currentStepIndex += 1
                    stepTimeElapsed = 0
                }
            }
        }
    }

    func timeString(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

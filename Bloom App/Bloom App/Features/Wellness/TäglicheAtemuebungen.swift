import SwiftUI
import UIKit

struct AtemuebungView: View {
    @Binding var selectedTab: String
    
    @State private var exerciseState: ExerciseState = .ready
    
    enum ExerciseState {
        case ready
        case countdown
        case active
        case finished
    }
    
    @State private var arcAngle: Double = 0
    @State private var statusText: String = ""
    @State private var secondsLeft: Int? = 3
    @State private var showTopGlow: Bool = false
    @State private var remainingRounds: Int = 10
    @State private var circleScale: CGFloat = 1.0
    @State private var countdownValue: Int = 5
    @State private var roundScale: CGFloat = 1.0
    
    @State private var isPaused: Bool = false
    @State private var isExerciseRunning: Bool = false

    // FIX: Task-Referenz zum sauberen Abbrechen der laufenden Übung
    @State private var exerciseTask: Task<Void, Never>? = nil

    var body: some View {
        ZStack {
            Color(
                red: 10/255,
                green: 17/255,
                blue: 33/255
            )
            .ignoresSafeArea()

            if exerciseState != .finished {
                VStack {
                    HStack {
                        
                        if exerciseState == .active {
                            
                            Button(action: {
                                isPaused.toggle()
                            }) {
                                Image(
                                    systemName: isPaused
                                    ? "play.fill"
                                    : "pause.fill"
                                )
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.1))
                                )
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                cancelExercise()
                            }) {
                                HStack(spacing: 6) {
                                    Text("Abbrechen")
                                    Image(systemName: "xmark.circle.fill")
                                }
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white.opacity(0.5))
                                .padding(.vertical, 8)
                                .padding(.horizontal, 15)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.1))
                                )
                            }
                            
                        } else if exerciseState == .ready {
                            
                            Button(action: {
                                withAnimation {
                                    selectedTab = "house"
                                }
                            }) {
                                HStack(spacing: 6) {}
                            }
                            
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 10)
                    
                    Spacer()
                }
                .zIndex(10)
            }

            VStack(spacing: 0) {
                
                switch exerciseState {
                    
                case .ready:
                    
                    Text("Tägliche Atemübungen")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.top, 85)
                    
                    Spacer()
                    
                    Button(action: {
                        startCountdownSequence()
                    }) {
                        VStack(spacing: 25) {
                            
                            ZStack {
                                Circle()
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(width: 150, height: 150)
                                    .blur(radius: 12)
                                
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                .blue,
                                                .blue.opacity(0.7)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(width: 110, height: 110)
                                
                                Image(systemName: "play.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white)
                            }
                            
                            Text("ÜBUNG STARTEN")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .tracking(3)
                        }
                    }
                    .padding(.bottom, 180)
                    
                    Spacer()

                case .countdown:
                    
                    Text("Tägliche Atemübungen")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.top, 85)
                    
                    Spacer()
                    
                    VStack(spacing: 20) {
                        
                        Text("Bereit machen...")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("\(countdownValue)")
                            .font(
                                .system(
                                    size: 160,
                                    weight: .bold,
                                    design: .rounded
                                )
                            )
                            .foregroundColor(.white)
                    }
                    .padding(.bottom, 175)
                    
                    Spacer()

                case .active:
                    
                    Text("Tägliche Atemübungen")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.top, 85)
                    
                    VStack(spacing: 15) {
                        
                        Text(
                            isPaused
                            ? "PAUSIERT"
                            : statusText.uppercased()
                        )
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(
                            isPaused
                            ? Color.white.opacity(0.3)
                            : Color(
                                red: 47/255,
                                green: 138/255,
                                blue: 177/255
                            )
                        )
                        .tracking(2)
                        
                        BreathingCircleView(
                            arcAngle: arcAngle,
                            showTopGlow: showTopGlow,
                            counterText: secondsLeft != nil
                            ? "\(secondsLeft!)"
                            : "",
                            circleScale: circleScale,
                            isPaused: isPaused
                        )
                        .opacity(isPaused ? 0.5 : 1.0)
                        
                        Text("Runde \(min(11 - remainingRounds, 10)) von 10")
                            .font(.title3)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))
                            .scaleEffect(roundScale)
                            .padding(.top, 5)
                    }
                    .padding(.top, 30)
                    
                    Spacer()
                    
                    RhythmInfoBox(
                        description: "Einatmen (3s) • Halten (1s) • Ausatmen (3s)"
                    )
                    .padding(.horizontal, 30)
                    .padding(.bottom, 160)

                case .finished:
                    
                    VStack(spacing: 0) {
                        
                        Spacer()
                            .frame(height: 40)
                        
                        Image("bloom")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 270, height: 270)
                            .shadow(
                                color: Color.blue.opacity(0.4),
                                radius: 30
                            )
                            .padding(.bottom, 30)
                        
                        Text("Gut gemacht!")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 15)
                        
                        Text("Wie fühlst du dich jetzt?")
                            .font(.system(size: 20))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.bottom, 70)
                        
                        VStack(spacing: 20) {
                            
                            Button(action: {
                                withAnimation {
                                    selectedTab = "house"
                                }
                            }) {
                                Text("Viel besser")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 65)
                                    .background(
                                        RoundedRectangle(cornerRadius: 35)
                                            .stroke(
                                                Color.white.opacity(0.2),
                                                lineWidth: 1.5
                                            )
                                    )
                            }
                            
                            Button(action: {
                                restart()
                            }) {
                                Text("Noch etwas unruhig")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 65)
                                    .background(
                                        RoundedRectangle(cornerRadius: 35)
                                            .stroke(
                                                Color.white.opacity(0.2),
                                                lineWidth: 1.5
                                            )
                                    )
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        Spacer()
                    }
                }
            }
        }
        .onAppear {
            if selectedTab == "wind_instant" {
                exerciseState = .active
                statusText = "Bereit?"
                selectedTab = "wind"
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    let task = Task {
                        await runExercise()
                    }
                    exerciseTask = task
                }
            }
        }
    }

    private func startCountdownSequence() {
        withAnimation {
            exerciseState = .countdown
        }
        
        countdownValue = 3
        
        Timer.scheduledTimer(
            withTimeInterval: 1.0,
            repeats: true
        ) { timer in
            
            if countdownValue > 1 {
                
                withAnimation(.spring()) {
                    countdownValue -= 1
                }
                
            } else {
                
                timer.invalidate()
                
                withAnimation {
                    exerciseState = .active
                }
                
                statusText = "Bereit?"
                secondsLeft = nil
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    let task = Task {
                        await runExercise()
                    }
                    exerciseTask = task
                }
            }
        }
    }

    private func restart() {
        remainingRounds = 10
        isPaused = false
        
        withAnimation {
            exerciseState = .ready
        }
    }
    
    // FIX: Task canceln + Arc sofort mit .none-Animation auf 0 zurücksetzen,
    // damit kein weiterer Umlauf mehr sichtbar ist.
    private func cancelExercise() {
        // 1. Task sofort stoppen – keine neuen arcAngle-Updates mehr
        exerciseTask?.cancel()
        exerciseTask = nil
        isExerciseRunning = false
        isPaused = false

        // 2. Arc-Winkel OHNE Animation zurücksetzen → kein Nachlauf
        withAnimation(.none) {
            arcAngle = 0
            circleScale = 1.0
        }

        // 3. Zurück zur Ready-View
        withAnimation {
            exerciseState = .ready
        }
    }

    @MainActor
    private func runExercise() async {
        isExerciseRunning = true
        remainingRounds = 10
        
        while remainingRounds > 0 && isExerciseRunning {
            
            if Task.isCancelled { break }
            
            if !isPaused {
                
                withAnimation(.easeInOut(duration: 0.8)) {
                    roundScale = 1.2
                }
                
                try? await Task.sleep(nanoseconds: 800_000_000)
                
                withAnimation(.easeInOut(duration: 0.8)) {
                    roundScale = 1.0
                }
                
                await inhale()
                await hold(1, text: "Halten", glow: true)
                await exhale()
                
                remainingRounds -= 1
                
                if remainingRounds == 0 {
                    break
                }
                
                await hold(2, text: "Pause", glow: false)
                
            } else {
                try? await Task.sleep(nanoseconds: 200_000_000)
            }
        }
        
        if isExerciseRunning && !Task.isCancelled {
            withAnimation {
                exerciseState = .finished
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    // Animiert den Arc-Pfeil über die gegebene Dauer von startAngle nach endAngle,
    // Sekunde für Sekunde. Beim Cancel bricht die Schleife sofort ab –
    // kein ausstehender withAnimation-Block läuft mehr.
    @MainActor
    private func animateArc(
        from startAngle: Double,
        to endAngle: Double,
        toScale: CGFloat,
        duration: Int,
        text: String,
        glow: Bool
    ) async {
        guard isExerciseRunning && !Task.isCancelled else { return }

        statusText = text
        secondsLeft = duration
        showTopGlow = glow

        let totalSteps = duration * 10           // 10 Schritte pro Sekunde
        let stepDuration: UInt64 = 100_000_000   // 0.1 s in Nanosekunden
        let angleDiff = endAngle - startAngle
        let scaleDiff = toScale - circleScale

        for step in 0..<totalSteps {
            if Task.isCancelled || !isExerciseRunning { return }

            while isPaused {
                if Task.isCancelled || !isExerciseRunning { return }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }

            try? await Task.sleep(nanoseconds: stepDuration)

            let progress = Double(step + 1) / Double(totalSteps)
            let eased = (1.0 - cos(.pi * progress)) / 2.0

            withAnimation(.linear(duration: 0.1)) {
                arcAngle    = startAngle + angleDiff * eased
                circleScale = 1.0 + scaleDiff * eased
            }

            // Ganze Sekunden-Countdown aktualisieren
            let remaining = duration - (step + 1) / 10
            if (step + 1) % 10 == 0 {
                secondsLeft = remaining
            }
        }

        showTopGlow = false
    }

    @MainActor
    private func inhale() async {
        let startAngle = arcAngle
        await animateArc(from: startAngle, to: startAngle + 360, toScale: 1.1,
                         duration: 3, text: "Einatmen", glow: false)
    }

    @MainActor
    private func exhale() async {
        let startAngle = arcAngle
        await animateArc(from: startAngle, to: startAngle - 360, toScale: 0.9,
                         duration: 3, text: "Ausatmen", glow: false)
    }

    @MainActor
    private func hold(_ seconds: Int, text: String, glow: Bool) async {
        guard isExerciseRunning && !Task.isCancelled else { return }

        statusText = text
        secondsLeft = seconds
        showTopGlow = glow

        // Arc bleibt stehen – nur Countdown zählt runter
        var elapsed = 0
        while elapsed < seconds && isExerciseRunning && !Task.isCancelled {
            if !isPaused {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                elapsed += 1
                secondsLeft = seconds - elapsed
            } else {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }

        showTopGlow = false
    }
}

struct BreathingCircleView: View {
    let arcAngle: Double
    let showTopGlow: Bool
    let counterText: String
    let circleScale: CGFloat
    let isPaused: Bool

    private let lightBlue = Color(red: 47/255, green: 138/255, blue: 177/255)

    var body: some View {
        ZStack {
            OrbitDotsRing()
                .frame(width: 280, height: 280)
                .opacity(0.3)

            Circle()
                .trim(from: 0, to: 0.15)
                .stroke(lightBlue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 280, height: 280)
                .rotationEffect(.degrees(arcAngle - 90))

            if showTopGlow {
                Circle()
                    .fill(lightBlue.opacity(0.3))
                    .frame(width: 20, height: 20)
                    .blur(radius: 8)
                    .offset(y: -140)
            }

            Circle()
                .fill(
                    LinearGradient(
                        colors: [lightBlue, Color(red: 18/255, green: 32/255, blue: 62/255)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 200, height: 200)
                .scaleEffect(circleScale)
                .shadow(color: lightBlue.opacity(0.3), radius: 25)

            Text(counterText)
                .font(.system(size: 65, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
    }
}

struct OrbitDotsRing: View {
    var body: some View {
        ZStack {
            ForEach(0..<12) { i in
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 6)
                    .offset(y: -140)
                    .rotationEffect(.degrees(Double(i) * 30))
            }
        }
    }
}

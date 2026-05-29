import SwiftUI

struct BreathingTechnique {
    let title: String
    let inhale: Int
    let hold1: Int
    let exhale: Int
    let hold2: Int
    let totalRounds: Int
    let description: String
}

struct BreathingSpaceView: View {
    @Environment(\.dismiss) var dismiss
    
    var selectedType: String = "4-7-8"
    
    private var technique: BreathingTechnique {
        switch selectedType {
        case "box":
            return BreathingTechnique(title: "Box Breathing", inhale: 4, hold1: 4, exhale: 4, hold2: 4, totalRounds: 8, description: "Ein (4s) • Halt (4s) • Aus (4s) • Halt (4s)")
        case "herz":
            return BreathingTechnique(title: "Herz-Kohärenz", inhale: 5, hold1: 0, exhale: 5, hold2: 0, totalRounds: 10, description: "Ein (5s) • Aus (5s)")
        case "bauch":
            return BreathingTechnique(title: "Bauchatmung", inhale: 4, hold1: 0, exhale: 6, hold2: 0, totalRounds: 10, description: "Ein (4s) • Aus (6s)")
        case "cyclic":
            return BreathingTechnique(title: "Cyclic Sighing", inhale: 4, hold1: 1, exhale: 6, hold2: 0, totalRounds: 10, description: "Ein (4s) • Halt (1s) • Aus (6s)")
        case "4-2-4":
            return BreathingTechnique(title: "4-2-4 Atmung", inhale: 4, hold1: 2, exhale: 4, hold2: 0, totalRounds: 8, description: "Ein (4s) • Halt (2s) • Aus (4s)")
        case "5-5":
            return BreathingTechnique(title: "5-5 Atmung", inhale: 5, hold1: 0, exhale: 5, hold2: 0, totalRounds: 10, description: "Ein (5s) • Aus (5s)")
        default:
            return BreathingTechnique(title: "4-7-8 Methode", inhale: 4, hold1: 7, exhale: 8, hold2: 0, totalRounds: 5, description: "Ein (4s) • Halt (7s) • Aus (8s)")
        }
    }

    @State private var exerciseState: ExerciseState = .ready
    enum ExerciseState { case ready, countdown, active, finished }
    
    @State private var isPaused = false
    @State private var arcAngle: Double = 0
    @State private var statusText: String = ""
    @State private var secondsLeft: Int? = nil
    @State private var showTopGlow: Bool = false
    @State private var remainingRounds: Int = 1
    @State private var circleScale: CGFloat = 1.0
    @State private var countdownValue: Int = 3

    let themeBlue = Color(red: 47/255, green: 138/255, blue: 177/255)
    let darkBG = Color(red: 10/255, green: 17/255, blue: 33/255)

    var body: some View {
        ZStack {
            darkBG.ignoresSafeArea()

            // Header Navigation & Steuerung
            if exerciseState != .finished {
                VStack {
                    HStack {
                        Button(action: {
                            if exerciseState == .active {
                                isPaused.toggle()
                            } else {
                                dismiss()
                            }
                        }) {
                            Image(systemName: exerciseState == .active ? (isPaused ? "play.fill" : "pause.fill") : "chevron.left")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(12)
                                .background(Circle().fill(Color.white.opacity(0.08)))
                        }
                        
                        Spacer()

                        if exerciseState == .active {
                            Button(action: {
                                exerciseState = .ready
                                dismiss()
                            }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding(12)
                                    .background(Circle().fill(Color.red.opacity(0.15)))
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    Spacer()
                }
                .zIndex(10)
            }

            VStack(spacing: 0) {
                switch exerciseState {
                case .ready:
                    readyScreen
                case .countdown:
                    countdownScreen
                case .active:
                    activeExerciseScreen
                case .finished:
                    finishedScreen
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    private var readyScreen: some View {
        VStack {
            Text(technique.title)
                .font(.system(size: 24, weight: .bold)).foregroundStyle(.white).padding(.top, 60)
            Spacer()
            Button(action: { startCountdownSequence() }) {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(themeBlue.opacity(0.1)).frame(width: 120, height: 120).blur(radius: 10)
                        Circle().fill(LinearGradient(colors: [themeBlue, themeBlue.opacity(0.7)], startPoint: .top, endPoint: .bottom)).frame(width: 90, height: 90)
                        Image(systemName: "play.fill").font(.system(size: 35)).foregroundColor(.white)
                    }
                    Text("STARTEN").font(.system(size: 14, weight: .bold)).foregroundColor(.white).tracking(2)
                }
            }
            .padding(.bottom, 150)
            Spacer()
        }
    }

    private var countdownScreen: some View {
        Text("\(countdownValue)")
            .font(.system(size: 120, weight: .bold, design: .rounded))
            .foregroundColor(.white)
    }

    private var activeExerciseScreen: some View {
        VStack(spacing: 25) {
            Text(technique.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
                .padding(.top, 60)
            
            VStack(spacing: 25) {
                Text(isPaused ? "PAUSIERT" : statusText.uppercased())
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(isPaused ? Color.white.opacity(0.4) : themeBlue)
                    .tracking(3)
                
                SmallBreathingCircleView(arcAngle: arcAngle, showTopGlow: showTopGlow, counterText: secondsLeft != nil ? "\(secondsLeft!)" : "", circleScale: circleScale)
                    .opacity(isPaused ? 0.6 : 1.0)
                
                Text("Runde \(remainingRounds) von \(technique.totalRounds)")
                    .font(.system(size: 16, weight: .medium)).foregroundColor(.white.opacity(0.5))
            }
            .padding(.top, 20)
            
            Spacer()
            
            // Die Info-Box ist jetzt nur noch reiner Text und sieht nicht mehr aus wie ein Button
            RhythmInfoBox(description: technique.description)
                .padding(.horizontal, 40)
                .padding(.bottom, 80)
        }
    }

    private var finishedScreen: some View {
        VStack(spacing: 25) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80)).foregroundColor(themeBlue).shadow(color: themeBlue.opacity(0.3), radius: 20)
            
            VStack(spacing: 10) {
                Text("Fertig").font(.system(size: 32, weight: .bold)).foregroundColor(.white)
                Text("Gut gemacht!").font(.system(size: 18)).foregroundColor(.white.opacity(0.5))
            }
            
            Button(action: { dismiss() }) {
                Text("Schließen").font(.system(size: 16, weight: .semibold)).foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 55).background(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
            }
            .padding(.horizontal, 60)
            .padding(.top, 20)
            Spacer()
        }
    }

    // Setzt alle Werte korrekt zurück, bevor es losgeht
    private func startCountdownSequence() {
        countdownValue = 3
        isPaused = false
        arcAngle = 0
        circleScale = 1.0
        
        withAnimation { exerciseState = .countdown }
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdownValue > 1 {
                withAnimation(.spring()) { countdownValue -= 1 }
            } else {
                timer.invalidate()
                withAnimation { exerciseState = .active }
                Task { await runDynamicExercise() }
            }
        }
    }

    @MainActor
    private func runDynamicExercise() async {
        remainingRounds = 1
        while remainingRounds <= technique.totalRounds {
            if exerciseState != .active { break }

            await performPhase(text: "Einatmen", duration: technique.inhale, targetScale: 1.25, targetAngle: 360)

            if technique.hold1 > 0 && exerciseState == .active {
                showTopGlow = true
                await performPhase(text: "Halten", duration: technique.hold1, targetScale: 1.25, targetAngle: 360)
                showTopGlow = false
            }

            if exerciseState == .active {
                await performPhase(text: "Ausatmen", duration: technique.exhale, targetScale: 1.0, targetAngle: 0)
            }

            if technique.hold2 > 0 && exerciseState == .active {
                await performPhase(text: "Halten", duration: technique.hold2, targetScale: 1.0, targetAngle: 0)
            }

            remainingRounds += 1
        }

        if exerciseState == .active {
            withAnimation { exerciseState = .finished }
        }
    }

    // Geteilte Animation: Sorgt dafür, dass der Kreis bei Pause SOFORT anhält
    private func performPhase(text: String, duration: Int, targetScale: CGFloat, targetAngle: Double) async {
        statusText = text
        secondsLeft = duration
        
        let fps = 30
        let totalSteps = duration * fps
        let stepDuration = 1.0 / Double(fps)
        let sleepNanos = UInt64(stepDuration * 1_000_000_000)
        
        let startAngle = arcAngle
        let startScale = circleScale
        let angleDiff = targetAngle - startAngle
        let scaleDiff = targetScale - startScale
        
        var currentStep = 0
        
        while currentStep < totalSteps {
            if !isPaused {
                try? await Task.sleep(nanoseconds: sleepNanos)
                currentStep += 1
                
                let progress = Double(currentStep) / Double(totalSteps)
                
                // Weiches Ein- und Ausfedern (EaseInOut)
                let easedProgress = (1.0 - cos(.pi * progress)) / 2.0
                
                withAnimation(.linear(duration: stepDuration)) {
                    arcAngle = startAngle + (angleDiff * easedProgress)
                    circleScale = startScale + (scaleDiff * easedProgress)
                }
                
                // Aktualisiert die restlichen Sekunden
                if currentStep % fps == 0 {
                    secondsLeft = duration - (currentStep / fps)
                }
            } else {
                // Bei Pause: Stoppt jede Bewegung und wartet
                try? await Task.sleep(nanoseconds: 100_000_000) // Prüft alle 0.1s
            }
            
            // Bricht ab, wenn der Nutzer das "X" drückt
            if exerciseState != .active { break }
        }
    }
}

// Die Box sieht jetzt aus wie informativer Text und NICHT mehr wie ein Button
struct RhythmInfoBox: View {
    let description: String
    var body: some View {
        VStack(spacing: 8) {
            Text("RHYTHMUS")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white.opacity(0.4))
                .tracking(2)
            Text(description)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 15)
    }
}

struct SmallBreathingCircleView: View {
    let arcAngle: Double; let showTopGlow: Bool; let counterText: String; let circleScale: CGFloat
    let lightBlue = Color(red: 47/255, green: 138/255, blue: 177/255)
    
    var body: some View {
        ZStack {
            SmallOrbitDotsRing().frame(width: 230, height: 230).opacity(0.3)
            Circle().trim(from: 0, to: 0.15).stroke(lightBlue, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .frame(width: 230, height: 230).rotationEffect(.degrees(arcAngle - 90))
            Circle().fill(LinearGradient(colors: [lightBlue, Color(red: 18/255, green: 32/255, blue: 62/255)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 160, height: 160).scaleEffect(circleScale)
                .shadow(color: lightBlue.opacity(0.3), radius: 20)
            Text(counterText).font(.system(size: 55, weight: .bold, design: .rounded)).foregroundColor(.white)
        }
    }
}

struct SmallOrbitDotsRing: View {
    var body: some View {
        ZStack {
            ForEach(0..<12) { i in
                Circle().fill(Color.white.opacity(0.1)).frame(width: 5)
                    .offset(y: -115).rotationEffect(.degrees(Double(i) * 30))
            }
        }
    }
}

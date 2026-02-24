import SwiftUI
import Combine

// MARK: - Datenmodell
struct SessionStep: Identifiable {
    let id = UUID()
    let instruction: String
    let duration: Int
    let movementType: MovementType
}

enum MovementType {
    case grounding, tapChest, shoulderCircle, tenseMuscles, armStroke, selfHug, heelsLift, bounce, finished
}

struct MovementSessionView: View {
    let exerciseTitle: String
    @Environment(\.dismiss) var dismiss
    
    @State private var steps: [SessionStep] = []
    @State private var currentStepIndex = 0
    @State private var isPaused = false
    @State private var stepTimeElapsed = 0
    @State private var isFinished = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private var totalRemainingTime: Int {
        let currentRemaining = steps.indices.contains(currentStepIndex) ? (steps[currentStepIndex].duration - stepTimeElapsed) : 0
        let futureStepsTotal = steps.indices.suffix(from: currentStepIndex + 1).reduce(0) { $0 + steps[$1].duration }
        return currentRemaining + futureStepsTotal
    }
    
    private var formattedTotalTime: String {
        let mins = totalRemainingTime / 60
        let secs = totalRemainingTime % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var body: some View {
        ZStack {
            Color(red: 10/255, green: 15/255, blue: 25/255).ignoresSafeArea()
            
            VStack {
                HStack(alignment: .top) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 5) {
                            Image(systemName: "xmark")
                            Text("Abbrechen")
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Capsule().fill(Color.white.opacity(0.05)))
                    }
                    Spacer()
                    if !isFinished && !steps.isEmpty {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(formattedTotalTime).font(.system(size: 22, weight: .bold, design: .monospaced)).foregroundColor(.white)
                            Text("Satz \(currentStepIndex + 1) von \(steps.count)").font(.system(size: 12)).foregroundColor(.blue.opacity(0.8))
                        }
                    }
                }
                .padding([.horizontal, .top], 20)
                Spacer()
            }.zIndex(10)

            VStack(spacing: 0) {
                Text(exerciseTitle.uppercased()).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundColor(.blue.opacity(0.5)).padding(.top, 80)
                Spacer()
                if !steps.isEmpty {
                    VStack(spacing: 30) {
                        Text(isFinished ? "Hervorragend!" : steps[currentStepIndex].instruction)
                            .font(.system(size: 24, weight: .semibold, design: .rounded)).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal, 40)
                            .animation(.easeInOut, value: currentStepIndex)
                        
                        ThreeDFigureView(type: isFinished ? .finished : steps[currentStepIndex].movementType, isPaused: isPaused)
                            .frame(width: 200, height: 260)
                    }
                }
                Spacer()
                if !isFinished && !steps.isEmpty {
                    VStack(spacing: 35) {
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.1)).frame(width: 240, height: 6)
                            Capsule().fill(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                                .frame(width: 240 * CGFloat(stepTimeElapsed) / CGFloat(steps[currentStepIndex].duration), height: 6)
                        }
                        Button(action: { withAnimation { isPaused.toggle() } }) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill").font(.title).foregroundColor(.white).frame(width: 85, height: 85)
                                .background(Circle().fill(Color.white.opacity(0.05))).overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                        }
                    }.padding(.bottom, 60)
                } else if isFinished {
                    VStack(spacing: 15) {
                        Button(action: { restartExercise() }) {
                            Label("Wiederholen", systemImage: "arrow.clockwise").font(.headline).foregroundColor(.white).frame(width: 240, height: 60).background(Color.blue).cornerRadius(20)
                        }
                        Button(action: { dismiss() }) {
                            Text("Beenden").font(.headline).foregroundColor(.white.opacity(0.7)).frame(width: 240, height: 60).background(Color.white.opacity(0.1)).cornerRadius(20)
                        }
                    }.padding(.bottom, 60)
                }
            }
        }
        .onAppear { loadExerciseData() }
        .onReceive(timer) { _ in updateTimer() }
    }
    
    private func loadExerciseData() {
        switch exerciseTitle {
        case "Erdung (Stehen)":
            steps = [
                SessionStep(instruction: "Sicherer Stand: Gewicht leicht verlagern", duration: 75, movementType: .grounding),
                SessionStep(instruction: "Füße fest in den Boden drücken", duration: 90, movementType: .grounding)
            ]
        case "Schultern & Oberkörper":
            steps = [
                SessionStep(instruction: "Schulterkreisen sanft mit der Atmung", duration: 60, movementType: .shoulderCircle),
                SessionStep(instruction: "Brustkorb sanft abklopfen", duration: 75, movementType: .tapChest)
            ]
        case "Muskel-Anspannung kurz":
            steps = [
                SessionStep(instruction: "Fäuste ballen (5s halten) & lösen", duration: 90, movementType: .tenseMuscles),
                SessionStep(instruction: "Beine/Gesäß anspannen & lösen", duration: 90, movementType: .tenseMuscles)
            ]
        case "Kurze Selbstberührung":
            steps = [
                SessionStep(instruction: "Arme langsam ausstreichen", duration: 90, movementType: .armStroke),
                SessionStep(instruction: "Selbst-Umarmung: Halten & Atmen", duration: 90, movementType: .selfHug)
            ]
        case "Mini-Bewegung":
            steps = [
                SessionStep(instruction: "Mini-Hampelmänner: Fersen leicht heben", duration: 45, movementType: .heelsLift),
                SessionStep(instruction: "Sanftes Auf-und-ab-Federn", duration: 75, movementType: .bounce)
            ]
        default:
            steps = []
        }
    }

    private func updateTimer() {
        guard !isPaused && !isFinished && !steps.isEmpty else { return }
        stepTimeElapsed += 1
        if stepTimeElapsed >= steps[currentStepIndex].duration {
            if currentStepIndex < steps.count - 1 {
                withAnimation {
                    currentStepIndex += 1
                    stepTimeElapsed = 0
                }
            } else {
                withAnimation { isFinished = true }
            }
        }
    }

    private func restartExercise() {
        currentStepIndex = 0
        stepTimeElapsed = 0
        isFinished = false
        isPaused = false
    }
}

// MARK: - Animiertes 3D Männchen
struct ThreeDFigureView: View {
    var type: MovementType
    var isPaused: Bool
    @State private var animPhase: CGFloat = 0

    var body: some View {
        ZStack {
            // Beine
            HStack(spacing: 22) {
                Capsule().fill(bodyGrad).frame(width: 20, height: 65)
                    .offset(y: legOffset)
                Capsule().fill(bodyGrad).frame(width: 20, height: 65)
                    .offset(y: legOffset)
            }.offset(y: 80)

            // Torso & Kopf
            ZStack {
                Capsule().fill(bodyGrad).frame(width: 55, height: 95)
                Circle().fill(headGrad).frame(width: 45, height: 45)
                    .offset(y: headOffset)
                
                // Arme
                ZStack {
                    arm(isLeft: true)
                    arm(isLeft: false)
                }
            }
            .offset(y: bodyOffset)
            .rotationEffect(.degrees(bodyRotation))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                animPhase = 1.0
            }
        }
    }
    
    // --- Dynamische Werte für Animationen ---
    
    var bodyGrad: LinearGradient { LinearGradient(colors: [.blue, Color(red: 0.1, green: 0.3, blue: 0.6)], startPoint: .top, endPoint: .bottom) }
    var headGrad: LinearGradient { LinearGradient(colors: [.white, .gray.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing) }

    @ViewBuilder
    func arm(isLeft: Bool) -> some View {
        Capsule().fill(bodyGrad).frame(width: 18, height: 75)
            .rotationEffect(.degrees(armAngle(isLeft: isLeft)), anchor: .top)
            .offset(x: isLeft ? -35 : 35, y: -5)
            .offset(x: armXOffset(isLeft: isLeft))
    }

    func armAngle(isLeft: Bool) -> Double {
        if isPaused { return isLeft ? 15 : -15 }
        switch type {
        case .shoulderCircle: return Double(isLeft ? -20 : 20) + (Double(animPhase) * 360) // Kreisen
        case .armStroke: return isLeft ? -40 : (animPhase * 40 - 20)
        case .selfHug: return isLeft ? 130 : -130
        case .tapChest: return isLeft ? (animPhase * 40 + 60) : (animPhase * -40 - 60)
        case .tenseMuscles: return isLeft ? (15 + animPhase * 5) : (-15 - animPhase * 5)
        case .finished: return isLeft ? -140 : 140
        default: return isLeft ? 15 : -15
        }
    }

    func armXOffset(isLeft: Bool) -> CGFloat {
        if type == .tapChest { return isLeft ? (animPhase * 15) : (animPhase * -15) }
        return 0
    }

    var bodyOffset: CGFloat {
        if type == .heelsLift { return -animPhase * 10 }
        if type == .bounce { return -animPhase * 20 }
        return 0
    }
    
    var legOffset: CGFloat {
        if type == .heelsLift || type == .bounce { return animPhase * 5 }
        return 0
    }

    var headOffset: CGFloat {
        if type == .shoulderCircle { return -70 + (animPhase * 3) }
        return -70
    }
    
    var bodyRotation: Double {
        if type == .grounding { return Double(animPhase * 4 - 2) }
        return 0
    }
}

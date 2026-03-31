//
//  Atemuebungen.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import SwiftUI
import UIKit

struct AtemuebungView: View {
    @Binding var selectedTab: String
    
    @State private var exerciseState: ExerciseState = .ready
    enum ExerciseState { case ready, countdown, active, finished }
    
    @State private var arcAngle: Double = 0
    @State private var statusText: String = ""
    @State private var secondsLeft: Int? = 3
    @State private var showTopGlow: Bool = false
    @State private var remainingRounds: Int = 10
    @State private var circleScale: CGFloat = 1.0
    @State private var countdownValue: Int = 5
    @State private var roundScale: CGFloat = 1.0
    
    // NEU: States für Pause und Abbruch-Kontrolle
    @State private var isPaused: Bool = false
    @State private var isExerciseRunning: Bool = false

    var body: some View {
        ZStack {
            Color(red: 10/255, green: 17/255, blue: 33/255).ignoresSafeArea()

            // MARK: - Navigation & Controls
            if exerciseState != .finished {
                VStack {
                    HStack {
                        if exerciseState == .active {
                            // PAUSE / PLAY BUTTON (Links)
                            Button(action: { isPaused.toggle() }) {
                                Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding(12)
                                    .background(Circle().fill(Color.white.opacity(0.1)))
                            }
                            .transition(.move(edge: .leading).combined(with: .opacity))
                            
                            Spacer()
                            
                            // ABBRECHEN BUTTON (Rechts)
                            Button(action: { cancelExercise() }) {
                                HStack(spacing: 6) {
                                    Text("Abbrechen")
                                    Image(systemName: "xmark.circle.fill")
                                }
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white.opacity(0.5))
                                .padding(.vertical, 8)
                                .padding(.horizontal, 15)
                                .background(Capsule().fill(Color.white.opacity(0.1)))
                            }
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                            
                        } else if exerciseState == .ready {
                            // ZURÜCK BUTTON (Nur im Start-Screen)
                            Button(action: { withAnimation { selectedTab = "house" } }) {
                                HStack(spacing: 6) {
                                    // Image(systemName: "chevron.left")
                                    // Text("Zurück")
                                    
                                    // Das ist der Zurück button ist aber unnötig
                                    
                                }
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                            }
                            .padding(.top, 15)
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
                        .font(.title).fontWeight(.bold).foregroundStyle(.white).padding(.top, 85)
                    Spacer()
                    Button(action: { startCountdownSequence() }) {
                        VStack(spacing: 25) {
                            ZStack {
                                Circle().fill(Color.blue.opacity(0.15)).frame(width: 150, height: 150).blur(radius: 12)
                                Circle().fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .top, endPoint: .bottom)).frame(width: 110, height: 110)
                                Image(systemName: "play.fill").font(.system(size: 50)).foregroundColor(.white)
                            }
                            Text("ÜBUNG STARTEN").font(.headline).fontWeight(.bold).foregroundColor(.white).tracking(3)
                        }
                    }
                    .padding(.bottom, 180)
                    Spacer()

                case .countdown:
                    Text("Tägliche Atemübungen")
                        .font(.title).fontWeight(.bold).foregroundStyle(.white).padding(.top, 85)
                    Spacer()
                    VStack(spacing: 20) {
                        Text("Bereit machen...").font(.title3).foregroundColor(.white.opacity(0.5))
                        Text("\(countdownValue)").font(.system(size: 160, weight: .bold, design: .rounded)).foregroundColor(.white).id("cnt_\(countdownValue)")
                    }
                    .padding(.bottom, 175)
                    Spacer()

                case .active:
                    Text("Tägliche Atemübungen")
                        .font(.title).fontWeight(.bold).foregroundStyle(.white).padding(.top, 85)
                    VStack(spacing: 15) {
                        Text(isPaused ? "PAUSIERT" : statusText.uppercased())
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(isPaused ? Color.white.opacity(0.3) : Color(red: 47/255, green: 138/255, blue: 177/255))
                            .tracking(2)
                        
                        BreathingCircleView(arcAngle: arcAngle, showTopGlow: showTopGlow, counterText: secondsLeft != nil ? "\(secondsLeft!)" : "", circleScale: circleScale)
                            .opacity(isPaused ? 0.5 : 1.0)
                        
                        Text("Runde \(min(11 - remainingRounds, 10)) von 10")
                            .font(.title3).fontWeight(.medium).foregroundColor(.white.opacity(0.8))
                            .scaleEffect(roundScale).padding(.top, 5)
                    }
                    .padding(.top, 30)
                    Spacer()
                    PracticeSequenceCard(title: "AKTUELLE ABFOLGE", sequenceName: "1-2-3 Technik", dotColor: Color(red: 47/255, green: 138/255, blue: 177/255)) {}
                        .padding(.horizontal, 30).padding(.bottom, 160)

                case .finished:
                                    VStack(spacing: 0) {
                                        Spacer().frame(height: 40)
                                        Image("bloom")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 270, height: 270)
                                            .shadow(color: Color.blue.opacity(0.4), radius: 30)
                                            .padding(.bottom, 30)
                                        
                                        // Hier wurde "Max" entfernt und alles in eine Zeile gepackt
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
                                            Button(action: { withAnimation { selectedTab = "house" } }) {
                                                Text("Viel besser")
                                                    .font(.system(size: 18, weight: .medium))
                                                    .foregroundColor(.white)
                                                    .frame(maxWidth: .infinity)
                                                    .frame(height: 65)
                                                    .background(RoundedRectangle(cornerRadius: 35).stroke(Color.white.opacity(0.2), lineWidth: 1.5))
                                            }
                                            Button(action: { restart() }) {
                                                Text("Noch etwas unruhig")
                                                    .font(.system(size: 18, weight: .medium))
                                                    .foregroundColor(.white)
                                                    .frame(maxWidth: .infinity)
                                                    .frame(height: 65)
                                                    .background(RoundedRectangle(cornerRadius: 35).stroke(Color.white.opacity(0.2), lineWidth: 1.5))
                                            }
                                        }
                                        .padding(.horizontal, 40)
                                        
                                        // Der flexible Spacer verhindert, dass das Layout über den Bildschirm hinausragt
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
                    Task { await runExercise() }
                }
            }
        }
    }

    // MARK: - Logik
    private func startCountdownSequence() {
        withAnimation { exerciseState = .countdown }
        countdownValue = 3
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdownValue > 1 {
                withAnimation(.spring()) { countdownValue -= 1 }
            } else {
                timer.invalidate()
                withAnimation { exerciseState = .active }
                statusText = "Bereit?"
                secondsLeft = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    Task { await runExercise() }
                }
            }
        }
    }

    private func restart() {
        remainingRounds = 10
        isPaused = false
        withAnimation { exerciseState = .ready }
    }
    
    private func cancelExercise() {
        isExerciseRunning = false
        isPaused = false
        withAnimation {
            exerciseState = .ready
            arcAngle = 0
            circleScale = 1.0
        }
    }

    @MainActor
    private func runExercise() async {
        isExerciseRunning = true
        remainingRounds = 10
        while remainingRounds > 0 && isExerciseRunning {
            if !isPaused {
                withAnimation(.easeInOut(duration: 0.8)) { roundScale = 1.2 }
                try? await Task.sleep(nanoseconds: 800_000_000)
                withAnimation(.easeInOut(duration: 0.8)) { roundScale = 1.0 }
                
                await inhale()
                await pause(1, text: "Halten", glow: true)
                await exhale()
                
                remainingRounds -= 1
                if remainingRounds == 0 { break }
                await pause(2, text: "Pause", glow: false)
            } else {
                try? await Task.sleep(nanoseconds: 200_000_000) // Warten bei Pause
            }
        }
        
        if isExerciseRunning {
            withAnimation { exerciseState = .finished }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    @MainActor private func inhale() async {
        guard isExerciseRunning else { return }
        statusText = "Einatmen"; secondsLeft = 3
        withAnimation(.easeInOut(duration: 3.0)) { circleScale = 1.1; arcAngle = 360 }
        
        var elapsed = 0
        while elapsed < 3 && isExerciseRunning {
            if !isPaused {
                secondsLeft = 3 - elapsed
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                elapsed += 1
            } else {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
    }

    @MainActor private func exhale() async {
        guard isExerciseRunning else { return }
        statusText = "Ausatmen"; secondsLeft = 3
        withAnimation(.easeInOut(duration: 3.0)) { circleScale = 0.9; arcAngle = -360 }
        
        var elapsed = 0
        while elapsed < 3 && isExerciseRunning {
            if !isPaused {
                secondsLeft = 3 - elapsed
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                elapsed += 1
            } else {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
    }

    @MainActor private func pause(_ seconds: Int, text: String, glow: Bool) async {
        guard isExerciseRunning else { return }
        statusText = text; secondsLeft = seconds; showTopGlow = glow; arcAngle = 0
        
        var elapsed = 0
        while elapsed < seconds && isExerciseRunning {
            if !isPaused {
                secondsLeft = seconds - elapsed
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                elapsed += 1
            } else {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        showTopGlow = false
    }
}

// MARK: - Subviews (Unverändert)
struct BreathingCircleView: View {
    let arcAngle: Double; let showTopGlow: Bool; let counterText: String; let circleScale: CGFloat
    let lightBlue = Color(red: 47/255, green: 138/255, blue: 177/255)
    
    var body: some View {
        ZStack {
            OrbitDotsRing().frame(width: 270, height: 270).opacity(0.4)
            Circle().trim(from: 0, to: 0.2).stroke(lightBlue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .frame(width: 270, height: 270).rotationEffect(.degrees(arcAngle - 90))
            if showTopGlow { Circle().fill(lightBlue).frame(width: 16, height: 16).offset(y: -135).shadow(color: lightBlue, radius: 10) }
            Circle().fill(LinearGradient(colors: [lightBlue, Color(red: 18/255, green: 32/255, blue: 62/255)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 190, height: 190).scaleEffect(circleScale)
            Text(counterText).font(.system(size: 70, weight: .bold, design: .rounded)).foregroundColor(.white)
        }
    }
}

struct PracticeSequenceCard: View {
    let title: String; let sequenceName: String; let dotColor: Color; let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
                Circle().fill(dotColor).frame(width: 12, height: 12)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.caption).fontWeight(.bold).foregroundColor(.white.opacity(0.5))
                    Text(sequenceName).font(.headline).foregroundColor(.white)
                }
                Spacer(); Image(systemName: "pencil").foregroundColor(.white.opacity(0.5))
            }
            .padding(20).background(RoundedRectangle(cornerRadius: 22).fill(Color.white.opacity(0.07)))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.1), lineWidth: 1))
        }
    }
}

struct OrbitDotsRing: View {
    var body: some View {
        ZStack {
            ForEach(0..<16) { i in
                Circle().fill(Color.white.opacity(i % 4 == 0 ? 0.2 : 0.1)).frame(width: i % 4 == 0 ? 10 : 6)
                    .offset(y: -135).rotationEffect(.degrees(Double(i) * 22.5))
            }
        }
    }
}

#Preview {
    AtemuebungView(selectedTab: .constant("wind"))
}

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

    var body: some View {
        ZStack {
            // Hintergrund-Farbe (optional, falls benötigt)
            Color.clear.ignoresSafeArea()

            // MARK: - Navigation (Abbrechen Button)
            if exerciseState != .countdown {
                VStack {
                    HStack {
                        Button(action: { withAnimation { selectedTab = "house" } }) {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                Text("Abbrechen")
                            }
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.top, 15)
                        Spacer()
                    }
                    .padding(.horizontal, 25)
                    Spacer()
                }
            }

            VStack(spacing: 0) {
                // TITEL: Festgelegter Abstand nach oben
                Text("Tägliche Atemübungen")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.top, 85)

                switch exerciseState {
                case .ready:
                    // START-SCREEN
                    Spacer()
                    Button(action: { startCountdownSequence() }) {
                        VStack(spacing: 25) {
                            ZStack {
                                Circle().fill(Color.blue.opacity(0.15)).frame(width: 150, height: 150).blur(radius: 12)
                                Circle().fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .top, endPoint: .bottom)).frame(width: 110, height: 110)
                                Image(systemName: "play.fill").font(.system(size: 50)).foregroundColor(.white)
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
                    // COUNTDOWN
                    Spacer()
                    VStack(spacing: 20) {
                        Text("Bereit machen...")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("\(countdownValue)")
                            .font(.system(size: 160, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .id("cnt_\(countdownValue)")
                    }
                    .padding(.bottom, 175)
                    Spacer()

                case .active:
                    // AKTIVE ÜBUNG
                    VStack(spacing: 15) {
                        Text(statusText.uppercased())
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color(red: 47/255, green: 138/255, blue: 177/255))
                            .tracking(2)
                        
                        BreathingCircleView(arcAngle: arcAngle, showTopGlow: showTopGlow, counterText: secondsLeft != nil ? "\(secondsLeft!)" : "", circleScale: circleScale)
                        
                        // Zeigt maximal Runde 10 von 10 an
                        Text("Runde \(min(11 - remainingRounds, 10)) von 10")
                            .font(.title3)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))
                            .scaleEffect(roundScale)
                            .padding(.top, 5)
                    }
                    .padding(.top, 30)
                    
                    Spacer() // Platz zwischen Rundenanzeige und Karte
                    
                    PracticeSequenceCard(title: "AKTUELLE ABFOLGE", sequenceName: "1-2-3 Technik", dotColor: Color(red: 47/255, green: 138/255, blue: 177/255)) {}
                        .padding(.horizontal, 30)
                        .padding(.bottom, 160) // Abstand zur TabBar unten

                case .finished:
                    // ABSCHLUSS-SCREEN
                    Spacer()
                    VStack(spacing: 35) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.green)
                            .shadow(color: .green.opacity(0.4), radius: 20)
                        
                        VStack(spacing: 10) {
                            Text("Hervorragend!")
                                .font(.largeTitle).fontWeight(.bold).foregroundColor(.white)
                            Text("Sitzung erfolgreich beendet.")
                                .font(.headline).foregroundColor(.white.opacity(0.6))
                        }
                        
                        VStack(spacing: 15) {
                            Button(action: { restart() }) {
                                Text("Nochmal")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 55)
                                    .background(Color.white.opacity(0.15))
                                    .cornerRadius(18)
                            }
                            
                            // Button führt zu nichts (keine Aktion im closure)
                            Button(action: { }) {
                                Text("Weitere Übungen")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 55)
                                    .background(Color.blue)
                                    .cornerRadius(18)
                            }
                        }
                        .padding(.horizontal, 50)
                    }
                    .padding(.bottom, 100)
                    Spacer()
                }
            }
        }
    }

    // MARK: - Logik
    private func startCountdownSequence() {
        withAnimation { exerciseState = .countdown }
        countdownValue = 5
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdownValue > 1 {
                withAnimation(.spring()) { countdownValue -= 1 }
            } else {
                timer.invalidate()
                withAnimation { exerciseState = .active }
                
                // Chill-Phase: 2 Sek ohne Zahl im Kreis
                statusText = "Bereit?"
                secondsLeft = nil
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    Task { await runExercise() }
                }
            }
        }
    }

    private func restart() {
        remainingRounds = 10
        withAnimation { exerciseState = .ready }
    }

    @MainActor
    private func runExercise() async {
        remainingRounds = 10
        while remainingRounds > 0 {
            // Beruhigender Runden-Plopp
            withAnimation(.easeInOut(duration: 0.8)) { roundScale = 1.2 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeInOut(duration: 0.8)) { roundScale = 1.0 }
            }
            
            await inhale()
            await pause(1, text: "Halten", glow: true)
            await exhale()
            
            remainingRounds -= 1
            
            // Sofortiger Stopp nach Runde 10
            if remainingRounds == 0 {
                break
            } else {
                await pause(2, text: "Pause", glow: false)
            }
        }
        withAnimation { exerciseState = .finished }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    @MainActor private func inhale() async {
        statusText = "Einatmen"; secondsLeft = 3
        withAnimation(.easeInOut(duration: 3.0)) { circleScale = 1.1; arcAngle = 360 }
        for s in stride(from: 3, through: 1, by: -1) { secondsLeft = s; try? await Task.sleep(nanoseconds: 1_000_000_000) }
    }

    @MainActor private func exhale() async {
        statusText = "Ausatmen"; secondsLeft = 3
        withAnimation(.easeInOut(duration: 3.0)) { circleScale = 0.9; arcAngle = -360 }
        for s in stride(from: 3, through: 1, by: -1) { secondsLeft = s; try? await Task.sleep(nanoseconds: 1_000_000_000) }
    }

    @MainActor private func pause(_ seconds: Int, text: String, glow: Bool) async {
        statusText = text; secondsLeft = seconds; showTopGlow = glow; arcAngle = 0
        for s in stride(from: seconds, through: 1, by: -1) { secondsLeft = s; try? await Task.sleep(nanoseconds: 1_000_000_000) }
        showTopGlow = false
    }
}

// MARK: - Subviews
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

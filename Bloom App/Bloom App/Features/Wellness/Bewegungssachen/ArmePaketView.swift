// Code 2 

import SwiftUI

struct ArmePaketView: View {
    let onNext: () -> Void

    @State private var sceneStart = Date()
    @State private var currentScreen: ArmScreenState = .introAndArmCircle

    @State private var isPaused = false
    @State private var pauseDate: Date? = nil
    @State private var totalPausedTime: TimeInterval = 0

    private let blue = Color(red: 47/255, green: 138/255, blue: 177/255)
    private let bg = Color(red: 10/255, green: 20/255, blue: 40/255)

    // Intro
    private let peekStart = 0.0
    private let peekEnd = 2.4
    private let firstBubbleStart = 0.8
    private let firstBubbleEnd = 5.2
    private let enterStart = 5.2
    private let enterEnd = 9.2
    private let wobbleStart = 9.2
    private let wobbleEnd = 12.4
    private let secondBubbleStart = 12.4
    private let secondBubbleEnd = 17.2
    private let countdownStart = 17.8
    private let countdownEnd = 20.8

    // Übung 1: Arme kreisen
    private let armCircleCountdownDuration = 20.8
    private let armCircleForwardRounds = 8
    private let armCircleBackwardRounds = 8
    private let armCircleSecondsPerCircle = 3.4
    private let armCirclePauseBetweenDirections = 2.0

    // Übung 2: Arm vor der Brust dehnen
    private let armStretchCountdownDuration = 3.0
    private let armStretchHoldDuration = 10.0
    private let armStretchSwitchPause = 2.0

    // Übung 3: Arme über dem Kopf dehnen
    private let overHeadCountdownDuration = 3.0
    private let overHeadHoldDuration = 10.0
    private let overHeadSwitchPause = 2.0

    var body: some View {
        switch currentScreen {
        case .introAndArmCircle:
            introAndArmCircleView
        case .nextArmExerciseInfo:
            nextArmExerciseInfoView
        case .armStretchExercise:
            armStretchExerciseView
        case .finalArmExerciseInfo:
            finalArmExerciseInfoView
        case .overHeadArmExercise:
            overHeadArmExerciseView
        case .packageOptions:
            packageOptionsView
        }
    }

    private var introAndArmCircleView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                ArmeExerciseLightBeam(
                    color: blue,
                    rotation: lightRotation(for: t),
                    opacity: lightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(topStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if let bubble = bubbleText(for: t) {
                            ArmeSpeechBubble(text: bubble)
                                .offset(x: -8, y: -180)
                        }

                        if t < armCircleCountdownDuration {
                            ArmIntroCharacterScene(
                                elapsed: t,
                                color: blue,
                                peekStart: peekStart,
                                peekEnd: peekEnd,
                                enterStart: enterStart,
                                enterEnd: enterEnd,
                                wobbleStart: wobbleStart,
                                wobbleEnd: wobbleEnd
                            )
                            .frame(width: 320, height: 390)
                        } else {
                            ArmCircleExerciseFigure(
                                elapsed: t,
                                color: blue,
                                countdownDuration: armCircleCountdownDuration,
                                forwardRounds: armCircleForwardRounds,
                                backwardRounds: armCircleBackwardRounds,
                                secondsPerCircle: armCircleSecondsPerCircle,
                                pauseBetweenDirections: armCirclePauseBetweenDirections
                            )
                            .frame(width: 320, height: 390)
                        }

                        if let countdown = countdownText(for: t) {
                            VStack {
                                Spacer()
                                Text(countdown)
                                    .font(.system(size: 72, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.bottom, 4)
                            }
                            .frame(width: 320, height: 390)
                        }
                    }
                    .frame(height: 390)

                    if let reps = armCircleRepetitionCounter(for: t) {
                        Text("Noch \(reps) Wiederholungen")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(armCircleCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(bottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if armCircleShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextArmExerciseInfo
                            }
                        } label: {
                            Text("Weiter")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 160, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .fill(blue.opacity(0.85))
                                )
                        }
                        .padding(.top, 12)
                    } else {
                        bottomExerciseControls(
                            backAction: {
                                resetTiming()
                                currentScreen = .introAndArmCircle
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextArmExerciseInfo
                            }
                        )
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear { resetTiming() }
    }

    private var nextArmExerciseInfoView: some View {
        ZStack {
            bg.ignoresSafeArea()

            ArmeExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Nächste Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Arm vor der Brust dehnen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .multilineTextAlignment(.center)

                ArmeSpeechBubble(text: "Das hast du richtig gut gemacht.\nJetzt dehnen wir deinen Arm\nganz in Ruhe.")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .introAndArmCircle
                        }
                    } label: {
                        Text("Zurück")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.12))
                            )
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .armStretchExercise
                        }
                    } label: {
                        Text("Weiter")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(blue.opacity(0.85))
                            )
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }

    private var armStretchExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                ArmeExerciseLightBeam(
                    color: blue,
                    rotation: armStretchLightRotation(for: t),
                    opacity: armStretchLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(armStretchTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if armStretchShowCompletionBubble(for: t) {
                            ArmeSpeechBubble(text: "Perfekt.\nJetzt ist es Zeit für die letzte Übung.\nWollen wir starten?")
                                .offset(x: -8, y: -180)
                        }

                        ArmStretchExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: armStretchCountdownDuration,
                            holdDuration: armStretchHoldDuration,
                            switchPause: armStretchSwitchPause
                        )
                        .frame(width: 320, height: 390)

                        if t < armStretchCountdownDuration {
                            VStack {
                                Spacer()
                                Text("\(max(1, 3 - Int(t)))")
                                    .font(.system(size: 72, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.bottom, 4)
                            }
                            .frame(width: 320, height: 390)
                        }
                    }
                    .frame(height: 390)

                    if let secs = armStretchRemainingCounter(for: t) {
                        Text("Noch \(secs) Sekunden")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(armStretchCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(armStretchBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if armStretchShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalArmExerciseInfo
                            }
                        } label: {
                            Text("Weiter")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 160, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .fill(blue.opacity(0.85))
                                )
                        }
                        .padding(.top, 12)
                    } else {
                        bottomExerciseControls(
                            backAction: {
                                resetTiming()
                                currentScreen = .nextArmExerciseInfo
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalArmExerciseInfo
                            }
                        )
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear { resetTiming() }
    }

    private var finalArmExerciseInfoView: some View {
        ZStack {
            bg.ignoresSafeArea()

            ArmeExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Letzte Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Arme über dem Kopf dehnen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .multilineTextAlignment(.center)

                ArmeSpeechBubble(text: "Perfekt.\nJetzt ist es Zeit für die letzte Übung.\nWollen wir starten?")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .armStretchExercise
                        }
                    } label: {
                        Text("Zurück")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.12))
                            )
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .overHeadArmExercise
                        }
                    } label: {
                        Text("Weiter")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(blue.opacity(0.85))
                            )
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }

    private var overHeadArmExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                ArmeExerciseLightBeam(
                    color: blue,
                    rotation: overHeadLightRotation(for: t),
                    opacity: overHeadLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(overHeadTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if overHeadShowCompletionBubble(for: t) {
                            ArmeSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                                .offset(x: -8, y: -180)
                        }

                        OverHeadArmExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: overHeadCountdownDuration,
                            holdDuration: overHeadHoldDuration,
                            switchPause: overHeadSwitchPause
                        )
                        .frame(width: 320, height: 390)

                        if t < overHeadCountdownDuration {
                            VStack {
                                Spacer()
                                Text("\(max(1, 3 - Int(t)))")
                                    .font(.system(size: 72, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.bottom, 4)
                            }
                            .frame(width: 320, height: 390)
                        }
                    }
                    .frame(height: 390)

                    if let secs = overHeadRemainingCounter(for: t) {
                        Text("Noch \(secs) Sekunden")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(overHeadCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(overHeadBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if overHeadShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .packageOptions
                            }
                        } label: {
                            Text("Weiter")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 160, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .fill(blue.opacity(0.85))
                                )
                        }
                        .padding(.top, 12)
                    } else {
                        bottomExerciseControls(
                            backAction: {
                                resetTiming()
                                currentScreen = .finalArmExerciseInfo
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .packageOptions
                            }
                        )
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear { resetTiming() }
    }

    private var packageOptionsView: some View {
        ZStack {
            bg.ignoresSafeArea()

            ArmeExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Paket abgeschlossen")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                ArmeSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                    .padding(.horizontal, 24)

                VStack(spacing: 14) {
                    Button {
                        resetTiming()
                        currentScreen = .introAndArmCircle
                    } label: {
                        Text("Paket wiederholen")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(blue.opacity(0.85))
                            )
                    }

                    Button {
                        onNext()
                    } label: {
                        Text("Zum nächsten Paket")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.14))
                            )
                    }

                    Button {
                        resetTiming()
                        currentScreen = .introAndArmCircle
                    } label: {
                        Text("Zur Startseite")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.10))
                            )
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }

    private func topControlBar(currentDate: Date) -> some View {
        HStack {
           

            Spacer()

            Button {
                togglePause(at: currentDate)
            } label: {
                Image(systemName: isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(blue.opacity(0.85))
                    )
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
       
    }

    private func bottomExerciseControls(
        backAction: @escaping () -> Void,
        restartAction: @escaping () -> Void,
        skipAction: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 12) {
            
            // Mitte: Neu Button
            Button(action: restartAction) {
                Text("Neu")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 140, height: 42)
                    .background(
                        Capsule()
                            .fill(blue.opacity(0.85))
                    )
            }

            // Unten: Zurück / Überspringen
            HStack {
                Button(action: backAction) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.left")
                        Text("Zurück")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.6))
                }

                Spacer()
                
                

                Button(action: skipAction) {
                    HStack(spacing: 5) {
                        Text("Überspringen")
                        Image(systemName: "arrow.right")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.6))
                }
            }
            .padding(.horizontal, 24)
            
        }
        .padding(.bottom, 20) // Abstand zum Screenrand
    }

    private func adjustedElapsed(at currentDate: Date) -> Double {
        let now = isPaused ? (pauseDate ?? currentDate) : currentDate
        return now.timeIntervalSince(sceneStart) - totalPausedTime
    }

    private func togglePause(at currentDate: Date) {
        if isPaused {
            if let pauseDate {
                totalPausedTime += currentDate.timeIntervalSince(pauseDate)
            }
            self.pauseDate = nil
            isPaused = false
        } else {
            pauseDate = currentDate
            isPaused = true
        }
    }

    private func cancelToStart() {
        resetTiming()
        currentScreen = .introAndArmCircle
    }

    private func resetTiming() {
        sceneStart = Date()
        isPaused = false
        pauseDate = nil
        totalPausedTime = 0
    }

    // MARK: Intro helpers

    private func bubbleText(for t: Double) -> String? {
        if t >= firstBubbleStart && t < firstBubbleEnd {
            return "Hey, schön, dass du da bist.\nJetzt sind unsere Arme dran.\nLass uns das ganz entspannt angehen."
        }

        if t >= secondBubbleStart && t < secondBubbleEnd {
            return "Manchmal verliert man kurz\ndas Gleichgewicht.\nWichtig ist, immer wieder\nin seine Mitte zurückzufinden."
        }

        if armCircleShowCompletionBubble(for: t) {
            return "Das hast du richtig gut gemacht.\nUnsere Arme sind jetzt\nschon viel lockerer."
        }

        return nil
    }

    private func countdownText(for t: Double) -> String? {
        if t < countdownStart || t >= countdownEnd { return nil }
        let local = t - countdownStart
        if local < 1 { return "3" }
        if local < 2 { return "2" }
        return "1"
    }

    private func topStatus(for t: Double) -> String {
        if t >= armCircleCountdownDuration {
            return armCircleShowCompletionBubble(for: t) ? "Fertig" : "Arme kreisen"
        }
        return ""
    }

    private func bottomText(for t: Double) -> String {
        if t >= countdownStart && t < countdownEnd {
            return "Bewegungsübung startet"
        }
        if t >= armCircleCountdownDuration {
            return armCircleBottomText(for: t)
        }
        return ""
    }

    private func introLightRotation(for t: Double) -> Double {
        if t < enterStart { return -18 }
        if t >= wobbleStart && t < wobbleEnd {
            let local = t - wobbleStart
            return -18 + sin(local * 3.2) * 14
        }
        return -18
    }

    private func lightRotation(for t: Double) -> Double {
        if t < armCircleCountdownDuration {
            return introLightRotation(for: t)
        }

        let forwardEnd = armCircleCountdownDuration + armCircleForwardTotal()
        let backwardStart = armCircleBackwardStart()
        let backwardEnd = armCircleExerciseEnd()

        if t < forwardEnd {
            let local = t - armCircleCountdownDuration
            return -18 - (local / armCircleSecondsPerCircle) * 140
        }
        if t < backwardStart {
            return -18
        }
        if t < backwardEnd {
            let local = t - backwardStart
            return -18 + (local / armCircleSecondsPerCircle) * 140
        }
        return -18
    }

    private func introLightOpacity(for t: Double) -> Double {
        if t >= wobbleStart && t < wobbleEnd { return 0.20 }
        if t >= countdownStart { return 0.16 }
        return 0.10
    }

    private func lightOpacity(for t: Double) -> Double {
        if t < armCircleCountdownDuration {
            return introLightOpacity(for: t)
        }

        let forwardEnd = armCircleCountdownDuration + armCircleForwardTotal()
        let backwardStart = armCircleBackwardStart()
        let backwardEnd = armCircleExerciseEnd()

        if t < forwardEnd { return 0.22 }
        if t < backwardStart { return 0.08 }
        if t < backwardEnd { return 0.22 }
        return 0.10
    }

    // MARK: Übung 1 helpers

    private func armCircleForwardTotal() -> Double {
        Double(armCircleForwardRounds) * armCircleSecondsPerCircle
    }

    private func armCircleBackwardStart() -> Double {
        armCircleCountdownDuration + armCircleForwardTotal() + armCirclePauseBetweenDirections
    }

    private func armCircleBackwardTotal() -> Double {
        Double(armCircleBackwardRounds) * armCircleSecondsPerCircle
    }

    private func armCircleExerciseEnd() -> Double {
        armCircleBackwardStart() + armCircleBackwardTotal()
    }

    private func armCircleShowCompletionBubble(for t: Double) -> Bool {
        t >= armCircleExerciseEnd()
    }

    private func armCircleBottomText(for t: Double) -> String {
        let forwardEnd = armCircleCountdownDuration + armCircleForwardTotal()
        let backwardStart = armCircleBackwardStart()
        let end = armCircleExerciseEnd()

        if t >= armCircleCountdownDuration && t < forwardEnd {
            return "\(armCircleForwardRounds)x nach vorne"
        }
        if t >= forwardEnd && t < backwardStart {
            return "Kurze Pause"
        }
        if t >= backwardStart && t < end {
            return "\(armCircleBackwardRounds)x nach hinten"
        }
        if t >= end {
            return "Gut gemacht"
        }
        return ""
    }

    private func armCircleRepetitionCounter(for t: Double) -> Int? {
        let forwardEnd = armCircleCountdownDuration + armCircleForwardTotal()
        let backwardStart = armCircleBackwardStart()
        let backwardEnd = armCircleExerciseEnd()

        if t >= armCircleCountdownDuration && t < forwardEnd {
            let local = t - armCircleCountdownDuration
            let completed = Int(floor(local / armCircleSecondsPerCircle))
            return max(armCircleForwardRounds - completed, 1)
        }

        if t >= backwardStart && t < backwardEnd {
            let local = t - backwardStart
            let completed = Int(floor(local / armCircleSecondsPerCircle))
            return max(armCircleBackwardRounds - completed, 1)
        }

        return nil
    }

    private func armCircleCounterPulse(for t: Double) -> CGFloat {
        let forwardEnd = armCircleCountdownDuration + armCircleForwardTotal()
        let backwardStart = armCircleBackwardStart()
        let backwardEnd = armCircleExerciseEnd()

        func pulse(local: Double) -> CGFloat {
            let frac = local.truncatingRemainder(dividingBy: armCircleSecondsPerCircle)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= armCircleCountdownDuration && t < forwardEnd {
            return pulse(local: t - armCircleCountdownDuration)
        }
        if t >= backwardStart && t < backwardEnd {
            return pulse(local: t - backwardStart)
        }
        return 1.0
    }

    // MARK: Übung 2 helpers

    private func armStretchLeftStart() -> Double { armStretchCountdownDuration }
    private func armStretchLeftEnd() -> Double { armStretchLeftStart() + armStretchHoldDuration }
    private func armStretchMiddleEnd() -> Double { armStretchLeftEnd() + armStretchSwitchPause }
    private func armStretchRightEnd() -> Double { armStretchMiddleEnd() + armStretchHoldDuration }
    private func armStretchFinalEnd() -> Double { armStretchRightEnd() + armStretchSwitchPause }

    private func armStretchShowCompletionBubble(for t: Double) -> Bool {
        t >= armStretchFinalEnd()
    }

    private func armStretchTopStatus(for t: Double) -> String {
        if t < armStretchCountdownDuration { return "Arm vor der Brust dehnen" }
        return armStretchShowCompletionBubble(for: t) ? "Fertig" : "Arm vor der Brust dehnen"
    }

    private func armStretchBottomText(for t: Double) -> String {
        if t < armStretchCountdownDuration {
            return "Bewegungsübung startet"
        }
        if t >= armStretchLeftStart() && t < armStretchLeftEnd() {
            return "10 Sekunden links halten"
        }
        if t >= armStretchLeftEnd() && t < armStretchMiddleEnd() {
            return "Seite wechseln"
        }
        if t >= armStretchMiddleEnd() && t < armStretchRightEnd() {
            return "10 Sekunden rechts halten"
        }
        if t >= armStretchRightEnd() && t < armStretchFinalEnd() {
            return "Kurz lösen"
        }
        if t >= armStretchFinalEnd() {
            return "Gut gemacht"
        }
        return ""
    }

    private func armStretchRemainingCounter(for t: Double) -> Int? {
        if t >= armStretchLeftStart() && t < armStretchLeftEnd() {
            return max(1, Int(ceil(armStretchLeftEnd() - t)))
        }
        if t >= armStretchMiddleEnd() && t < armStretchRightEnd() {
            return max(1, Int(ceil(armStretchRightEnd() - t)))
        }
        return nil
    }

    private func armStretchCounterPulse(for t: Double) -> CGFloat {
        func pulse(end: Double, current: Double) -> CGFloat {
            let frac = (end - current).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= armStretchLeftStart() && t < armStretchLeftEnd() {
            return pulse(end: armStretchLeftEnd(), current: t)
        }
        if t >= armStretchMiddleEnd() && t < armStretchRightEnd() {
            return pulse(end: armStretchRightEnd(), current: t)
        }
        return 1.0
    }

    private func armStretchLightRotation(for t: Double) -> Double {
        if t < armStretchCountdownDuration { return -18 }
        if t >= armStretchLeftStart() && t < armStretchLeftEnd() { return -28 }
        if t >= armStretchLeftEnd() && t < armStretchMiddleEnd() { return -18 }
        if t >= armStretchMiddleEnd() && t < armStretchRightEnd() { return -8 }
        if t >= armStretchRightEnd() && t < armStretchFinalEnd() { return -18 }
        return -18
    }

    private func armStretchLightOpacity(for t: Double) -> Double {
        if t < armStretchCountdownDuration { return 0.10 }
        if t >= armStretchLeftStart() && t < armStretchLeftEnd() { return 0.22 }
        if t >= armStretchMiddleEnd() && t < armStretchRightEnd() { return 0.22 }
        return 0.10
    }

    // MARK: Übung 3 helpers

    private func overHeadLeftStart() -> Double { overHeadCountdownDuration }
    private func overHeadLeftEnd() -> Double { overHeadLeftStart() + overHeadHoldDuration }
    private func overHeadMiddleEnd() -> Double { overHeadLeftEnd() + overHeadSwitchPause }
    private func overHeadRightEnd() -> Double { overHeadMiddleEnd() + overHeadHoldDuration }
    private func overHeadFinalEnd() -> Double { overHeadRightEnd() + overHeadSwitchPause }

    private func overHeadShowCompletionBubble(for t: Double) -> Bool {
        t >= overHeadFinalEnd()
    }

    private func overHeadTopStatus(for t: Double) -> String {
        if t < overHeadCountdownDuration { return "Arme über dem Kopf dehnen" }
        return overHeadShowCompletionBubble(for: t) ? "Fertig" : "Arme über dem Kopf dehnen"
    }

    private func overHeadBottomText(for t: Double) -> String {
        if t < overHeadCountdownDuration {
            return "Bewegungsübung startet"
        }
        if t >= overHeadLeftStart() && t < overHeadLeftEnd() {
            return "10 Sekunden links halten"
        }
        if t >= overHeadLeftEnd() && t < overHeadMiddleEnd() {
            return "Seite wechseln"
        }
        if t >= overHeadMiddleEnd() && t < overHeadRightEnd() {
            return "10 Sekunden rechts halten"
        }
        if t >= overHeadRightEnd() && t < overHeadFinalEnd() {
            return "Kurz lösen"
        }
        if t >= overHeadFinalEnd() {
            return "Gut gemacht"
        }
        return ""
    }

    private func overHeadRemainingCounter(for t: Double) -> Int? {
        if t >= overHeadLeftStart() && t < overHeadLeftEnd() {
            return max(1, Int(ceil(overHeadLeftEnd() - t)))
        }
        if t >= overHeadMiddleEnd() && t < overHeadRightEnd() {
            return max(1, Int(ceil(overHeadRightEnd() - t)))
        }
        return nil
    }

    private func overHeadCounterPulse(for t: Double) -> CGFloat {
        func pulse(end: Double, current: Double) -> CGFloat {
            let frac = (end - current).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= overHeadLeftStart() && t < overHeadLeftEnd() {
            return pulse(end: overHeadLeftEnd(), current: t)
        }
        if t >= overHeadMiddleEnd() && t < overHeadRightEnd() {
            return pulse(end: overHeadRightEnd(), current: t)
        }
        return 1.0
    }

    private func overHeadLightRotation(for t: Double) -> Double {
        if t < overHeadCountdownDuration { return -18 }
        if t >= overHeadLeftStart() && t < overHeadLeftEnd() { return -30 }
        if t >= overHeadLeftEnd() && t < overHeadMiddleEnd() { return -18 }
        if t >= overHeadMiddleEnd() && t < overHeadRightEnd() { return -6 }
        if t >= overHeadRightEnd() && t < overHeadFinalEnd() { return -18 }
        return -18
    }

    private func overHeadLightOpacity(for t: Double) -> Double {
        if t < overHeadCountdownDuration { return 0.10 }
        if t >= overHeadLeftStart() && t < overHeadLeftEnd() { return 0.22 }
        if t >= overHeadMiddleEnd() && t < overHeadRightEnd() { return 0.22 }
        return 0.10
    }
}

enum ArmScreenState {
    case introAndArmCircle
    case nextArmExerciseInfo
    case armStretchExercise
    case finalArmExerciseInfo
    case overHeadArmExercise
    case packageOptions
}

struct ArmIntroCharacterScene: View {
    let elapsed: Double
    let color: Color
    let peekStart: Double
    let peekEnd: Double
    let enterStart: Double
    let enterEnd: Double
    let wobbleStart: Double
    let wobbleEnd: Double

    var body: some View {
        ZStack {
            if elapsed < enterStart {
                ArmePeekHeadView(
                    color: color,
                    peekProgress: progress(elapsed, start: peekStart, end: peekEnd),
                    retreatProgress: 0
                )
            } else {
                ArmIntroFigure(
                    color: color,
                    elapsed: elapsed,
                    enterStart: enterStart,
                    enterEnd: enterEnd,
                    wobbleStart: wobbleStart,
                    wobbleEnd: wobbleEnd
                )
            }
        }
    }

    private func progress(_ t: Double, start: Double, end: Double) -> Double {
        let raw = (t - start) / (end - start)
        return min(max(raw, 0), 1)
    }
}

struct ArmePeekHeadView: View {
    let color: Color
    let peekProgress: Double
    let retreatProgress: Double

    var body: some View {
        let visible = smooth(peekProgress) * (1 - smooth(retreatProgress))
        let headX = lerp(-250, -112, visible)
        let neckStartX = lerp(-290, -156, visible)
        let shoulderX = lerp(-320, -188, visible)
        let elbowX = lerp(-344, -220, visible)

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: shoulderX, y: 208))
                path.addLine(to: CGPoint(x: elbowX, y: 194))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: neckStartX, y: 165))
                path.addLine(to: CGPoint(x: headX - 18, y: 165))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: headX, y: 165)
        }
    }

    private func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double {
        a + (b - a) * t
    }

    private func smooth(_ t: Double) -> Double {
        t * t * (3 - 2 * t)
    }
}

struct ArmIntroFigure: View {
    let color: Color
    let elapsed: Double
    let enterStart: Double
    let enterEnd: Double
    let wobbleStart: Double
    let wobbleEnd: Double

    var body: some View {
        let enterProgress = smooth(clamp((elapsed - enterStart) / (enterEnd - enterStart)))
        let baseX = lerp(-240, 0, enterProgress)

        let walkingTime = max(0, elapsed - enterStart)
        let walkingNow = elapsed < wobbleStart
        let swing = walkingNow ? sin(walkingTime * 4.2) : 0.0
        let bob = walkingNow ? abs(sin(walkingTime * 4.2)) * 8 : 0.0

        let wobble = wobbleAmount(elapsed: elapsed)
        let bodyRotation = wobble * 7
        let armBalance = armBalanceAmount(elapsed: elapsed)

        let headCenterX: CGFloat = 160 + CGFloat(wobble) * 10
        let headCenterY: CGFloat = 88
        let bodyTopX: CGFloat = 160
        let bodyTopY: CGFloat = 124
        let bodyBottomX: CGFloat = 160
        let bodyBottomY: CGFloat = 220
        let neckTopX: CGFloat = 160 + CGFloat(wobble) * 8
        let neckTopY: CGFloat = 116

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: bodyTopX, y: bodyTopY))
                path.addLine(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: 112 - armBalance * 20 + swing * 10, y: 165 - abs(armBalance) * 8))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: 208 + armBalance * 20 - swing * 10, y: 165 - abs(armBalance) * 8))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
                path.addLine(to: CGPoint(x: 126 - swing * 18, y: 300 + abs(swing) * 4))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
                path.addLine(to: CGPoint(x: 194 + swing * 18, y: 300 + abs(swing) * 4))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyTopX, y: bodyTopY))
                path.addLine(to: CGPoint(x: neckTopX, y: neckTopY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: headCenterX, y: headCenterY)
        }
        .rotationEffect(.degrees(bodyRotation))
        .offset(x: baseX, y: bob)
    }

    private func wobbleAmount(elapsed: Double) -> Double {
        if elapsed < wobbleStart || elapsed > wobbleEnd { return 0 }
        let local = (elapsed - wobbleStart) / (wobbleEnd - wobbleStart)
        return sin(local * .pi * 3.0) * (1 - local * 0.15)
    }

    private func armBalanceAmount(elapsed: Double) -> Double {
        if elapsed < wobbleStart || elapsed > wobbleEnd { return 0 }
        let local = elapsed - wobbleStart
        return sin(local * 6.2)
    }

    private func clamp(_ t: Double) -> Double {
        min(max(t, 0), 1)
    }

    private func smooth(_ t: Double) -> Double {
        t * t * (3 - 2 * t)
    }

    private func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double {
        a + (b - a) * t
    }
}

struct ArmCircleExerciseFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let forwardRounds: Int
    let backwardRounds: Int
    let secondsPerCircle: Double
    let pauseBetweenDirections: Double

    var body: some View {
        let forwardTotal = Double(forwardRounds) * secondsPerCircle
        let backwardStart = countdownDuration + forwardTotal + pauseBetweenDirections
        let backwardTotal = Double(backwardRounds) * secondsPerCircle

        let armOrbit = armCircleOffset(
            elapsed: elapsed,
            countdownDuration: countdownDuration,
            forwardTotal: forwardTotal,
            backwardStart: backwardStart,
            backwardTotal: backwardTotal
        )

        let headCenter = CGPoint(x: 160, y: 88)
        let bodyTop = CGPoint(x: 160, y: 124)
        let bodyBottom = CGPoint(x: 160, y: 220)

        let leftShoulder = CGPoint(x: 136, y: 148)
        let rightShoulder = CGPoint(x: 184, y: 148)

        let leftHand = CGPoint(x: 108 + armOrbit.width, y: 182 + armOrbit.height)
        let rightHand = CGPoint(x: 212 - armOrbit.width, y: 182 + armOrbit.height)

        ZStack {
            Path { path in
                path.move(to: bodyTop)
                path.addLine(to: bodyBottom)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: CGPoint(x: 126, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: CGPoint(x: 194, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: leftShoulder)
                path.addLine(to: leftHand)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: rightShoulder)
                path.addLine(to: rightHand)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(headCenter)
        }
    }

    private func armCircleOffset(
        elapsed: Double,
        countdownDuration: Double,
        forwardTotal: Double,
        backwardStart: Double,
        backwardTotal: Double
    ) -> CGSize {
        if elapsed < countdownDuration { return .zero }

        if elapsed < countdownDuration + forwardTotal {
            let local = elapsed - countdownDuration
            let angle = -(local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 26, height: sin(angle) * 26)
        }

        if elapsed < backwardStart { return .zero }

        if elapsed < backwardStart + backwardTotal {
            let local = elapsed - backwardStart
            let angle = (local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 26, height: sin(angle) * 26)
        }

        return .zero
    }
}

struct ArmStretchExerciseFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let holdDuration: Double
    let switchPause: Double

    var body: some View {
        let leftStart = countdownDuration
        let leftEnd = leftStart + holdDuration
        let middleEnd = leftEnd + switchPause
        let rightEnd = middleEnd + holdDuration
        let finalEnd = rightEnd + switchPause

        let pose = armStretchPose(
            elapsed: elapsed,
            leftStart: leftStart,
            leftEnd: leftEnd,
            middleEnd: middleEnd,
            rightEnd: rightEnd,
            finalEnd: finalEnd
        )

        let headCenter = CGPoint(x: 160, y: 88)
        let bodyTop = CGPoint(x: 160, y: 124)
        let bodyBottom = CGPoint(x: 160, y: 220)

        ZStack {
            Path { path in
                path.move(to: bodyTop)
                path.addLine(to: bodyBottom)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: CGPoint(x: 126, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: CGPoint(x: 194, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: pose.frontShoulderX, y: pose.frontShoulderY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.frontShoulderX, y: pose.frontShoulderY))
                path.addLine(to: CGPoint(x: pose.frontHandX, y: pose.frontHandY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: pose.backShoulderX, y: pose.backShoulderY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.backShoulderX, y: pose.backShoulderY))
                path.addLine(to: CGPoint(x: pose.backHandX, y: pose.backHandY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(headCenter)
        }
    }

    private func armStretchPose(
        elapsed: Double,
        leftStart: Double,
        leftEnd: Double,
        middleEnd: Double,
        rightEnd: Double,
        finalEnd: Double
    ) -> (frontShoulderX: CGFloat, frontShoulderY: CGFloat, frontHandX: CGFloat, frontHandY: CGFloat, backShoulderX: CGFloat, backShoulderY: CGFloat, backHandX: CGFloat, backHandY: CGFloat) {
        if elapsed < countdownDuration || (elapsed >= leftEnd && elapsed < middleEnd) || (elapsed >= rightEnd && elapsed < finalEnd) {
            return (136, 148, 108, 182, 184, 148, 212, 182)
        }

        if elapsed >= leftStart && elapsed < leftEnd {
            return (184, 148, 112, 142, 136, 148, 100, 156)
        }

        if elapsed >= middleEnd && elapsed < rightEnd {
            return (136, 148, 208, 142, 184, 148, 220, 156)
        }

        return (136, 148, 108, 182, 184, 148, 212, 182)
    }
}

struct OverHeadArmExerciseFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let holdDuration: Double
    let switchPause: Double

    var body: some View {
        let leftStart = countdownDuration
        let leftEnd = leftStart + holdDuration
        let middleEnd = leftEnd + switchPause
        let rightEnd = middleEnd + holdDuration
        let finalEnd = rightEnd + switchPause

        let pose = overHeadPose(
            elapsed: elapsed,
            leftStart: leftStart,
            leftEnd: leftEnd,
            middleEnd: middleEnd,
            rightEnd: rightEnd,
            finalEnd: finalEnd
        )

        let headCenter = CGPoint(x: 160, y: 88)
        let bodyTop = CGPoint(x: 160, y: 124)
        let bodyBottom = CGPoint(x: 160, y: 220)

        ZStack {
            Path { path in
                path.move(to: bodyTop)
                path.addLine(to: bodyBottom)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: CGPoint(x: 126, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: CGPoint(x: 194, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: pose.activeShoulderX, y: pose.activeShoulderY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.activeShoulderX, y: pose.activeShoulderY))
                path.addLine(to: CGPoint(x: pose.activeElbowX, y: pose.activeElbowY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.activeElbowX, y: pose.activeElbowY))
                path.addLine(to: CGPoint(x: pose.activeHandX, y: pose.activeHandY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: pose.helperShoulderX, y: pose.helperShoulderY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.helperShoulderX, y: pose.helperShoulderY))
                path.addLine(to: CGPoint(x: pose.helperHandX, y: pose.helperHandY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(headCenter)
        }
    }

    private func overHeadPose(
        elapsed: Double,
        leftStart: Double,
        leftEnd: Double,
        middleEnd: Double,
        rightEnd: Double,
        finalEnd: Double
    ) -> (
        activeShoulderX: CGFloat, activeShoulderY: CGFloat,
        activeElbowX: CGFloat, activeElbowY: CGFloat,
        activeHandX: CGFloat, activeHandY: CGFloat,
        helperShoulderX: CGFloat, helperShoulderY: CGFloat,
        helperHandX: CGFloat, helperHandY: CGFloat
    ) {
        if elapsed < countdownDuration || (elapsed >= leftEnd && elapsed < middleEnd) || (elapsed >= rightEnd && elapsed < finalEnd) {
            return (136, 148, 112, 176, 108, 182, 184, 148, 212, 182)
        }

        if elapsed >= leftStart && elapsed < leftEnd {
            return (136, 148, 144, 82, 132, 110, 184, 148, 146, 90)
        }

        if elapsed >= middleEnd && elapsed < rightEnd {
            return (184, 148, 176, 82, 188, 110, 136, 148, 174, 90)
        }

        return (136, 148, 112, 176, 108, 182, 184, 148, 212, 182)
    }
}

struct ArmeSpeechBubble: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(text)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(red: 10/255, green: 20/255, blue: 40/255))
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.white)
                )

            ArmeBubbleTail()
                .fill(Color.white)
                .frame(width: 28, height: 16)
                .offset(x: 28, y: -2)
        }
    }
}

struct ArmeBubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

struct ArmeExerciseLightBeam: View {
    let color: Color
    let rotation: Double
    let opacity: Double

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = geo.size.width

            ZStack {
                RoundedRectangle(cornerRadius: 120, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                color.opacity(0.00),
                                color.opacity(0.10),
                                color.opacity(0.26),
                                color.opacity(0.10),
                                color.opacity(0.00)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: w * 0.30, height: h * 1.35)
                    .blur(radius: 28)

                RoundedRectangle(cornerRadius: 90, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.00),
                                .white.opacity(0.05),
                                .white.opacity(0.12),
                                .white.opacity(0.05),
                                .white.opacity(0.00)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: w * 0.12, height: h * 1.20)
                    .blur(radius: 10)
            }
            .rotationEffect(.degrees(rotation))
            .position(x: w / 2, y: h / 2)
            .opacity(opacity)
            .blendMode(.screen)
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    ArmePaketView(onNext: {})
}

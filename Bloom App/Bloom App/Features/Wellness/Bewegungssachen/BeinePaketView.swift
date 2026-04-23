// Code 4 

import SwiftUI

struct BeinePaketView: View {
    let onNext: () -> Void

    @State private var sceneStart = Date()
    @State private var currentScreen: LegsScreenState = .introAndKneeLift

    @State private var isPaused = false
    @State private var pauseDate: Date? = nil
    @State private var totalPausedTime: TimeInterval = 0

    private let blue = Color(red: 47/255, green: 138/255, blue: 177/255)
    private let bg = Color(red: 10/255, green: 20/255, blue: 40/255)

    // Intro-Timing
    private let peekStart = 0.0
    private let peekEnd = 2.6
    private let firstBubbleStart = 0.8
    private let firstBubbleEnd = 5.2
    private let retreatStart = 5.2
    private let retreatEnd = 6.2
    private let enterStart = 6.2
    private let enterEnd = 10.2
    private let stumbleStart = 10.2
    private let stumbleEnd = 11.0
    private let secondBubbleStart = 11.0
    private let secondBubbleEnd = 15.4
    private let countdownStart = 15.8
    private let countdownEnd = 18.8

    // Übung 1: Knie heben
    private let kneeLiftCountdownDuration = 18.8
    private let kneeLiftLeftRounds = 8
    private let kneeLiftRightRounds = 8
    private let kneeLiftSecondsPerRep = 2.0
    private let kneeLiftPauseBetweenSides = 2.0

    // Übung 2: Bein nach hinten dehnen
    private let quadStretchCountdownDuration = 3.0
    private let quadStretchHoldDuration = 10.0
    private let quadStretchSwitchPause = 2.0

    // Übung 3: Fußgelenke kreisen
    private let ankleCircleCountdownDuration = 3.0
    private let ankleCircleLeftRounds = 8
    private let ankleCircleRightRounds = 8
    private let ankleCircleSecondsPerCircle = 2.8
    private let ankleCirclePauseBetweenSides = 2.0

    var body: some View {
        switch currentScreen {
        case .home:
            homeView
        case .introAndKneeLift:
            introAndKneeLiftView
        case .nextLegExerciseInfo:
            nextLegExerciseInfoView
        case .quadStretchExercise:
            quadStretchExerciseView
        case .finalLegExerciseInfo:
            finalLegExerciseInfoView
        case .ankleCircleExercise:
            ankleCircleExerciseView
        case .packageOptions:
            packageOptionsView
        }
    }

    private var homeView: some View {
        ZStack {
            bg.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Text("Startseite")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Hier kannst du später deinen echten Home-Screen anschließen.")
                    .font(.headline)
                    .foregroundStyle(Color.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Button {
                    resetTiming()
                    currentScreen = .introAndKneeLift
                } label: {
                    Text("Zurück zum Paket")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 220, height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(blue.opacity(0.85))
                        )
                }

                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }

    private var introAndKneeLiftView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                BeineExerciseLightBeam(
                    color: blue,
                    rotation: introLightRotation(for: t),
                    opacity: introLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    .frame(height: 12)

                    Text(introTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    

                    ZStack {
                        if let bubble = introBubbleText(for: t) {
                            BeineSpeechBubble(text: bubble)
                                .offset(x: -8, y: -180)
                        }

                        if t < kneeLiftCountdownDuration {
                            LegsIntroCharacterScene(
                                elapsed: t,
                                color: blue,
                                peekStart: peekStart,
                                peekEnd: peekEnd,
                                retreatStart: retreatStart,
                                retreatEnd: retreatEnd,
                                enterStart: enterStart,
                                enterEnd: enterEnd,
                                stumbleStart: stumbleStart,
                                stumbleEnd: stumbleEnd
                            )
                            .frame(width: 320, height: 390)
                        } else {
                            KneeLiftExerciseFigure(
                                elapsed: t,
                                color: blue,
                                countdownDuration: kneeLiftCountdownDuration,
                                leftRounds: kneeLiftLeftRounds,
                                rightRounds: kneeLiftRightRounds,
                                secondsPerRep: kneeLiftSecondsPerRep,
                                pauseBetweenSides: kneeLiftPauseBetweenSides
                            )
                            .frame(width: 320, height: 390)
                        }

                        if let countdown = introCountdownText(for: t) {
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

                    if let reps = kneeLiftRepetitionCounter(for: t) {
                        Text("Noch \(reps) Wiederholungen")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(kneeLiftCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(introBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if kneeLiftShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextLegExerciseInfo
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
                                currentScreen = .home
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextLegExerciseInfo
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

    private var nextLegExerciseInfoView: some View {
        ZStack {
            bg.ignoresSafeArea()

            BeineExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Nächste Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Bein nach hinten dehnen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))

                BeineSpeechBubble(text: "Das hast du richtig gut gemacht.\nJetzt dehnen wir deine Beine\nganz in Ruhe.")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .introAndKneeLift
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
                            currentScreen = .quadStretchExercise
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

    private var quadStretchExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                BeineExerciseLightBeam(
                    color: blue,
                    rotation: quadStretchLightRotation(for: t),
                    opacity: quadStretchLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(quadStretchTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if quadStretchShowCompletionBubble(for: t) {
                            BeineSpeechBubble(text: "Perfekt.\nJetzt kommt noch die letzte Übung.\nWollen wir starten?")
                                .offset(x: -8, y: -180)
                        }

                        QuadStretchExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: quadStretchCountdownDuration,
                            holdDuration: quadStretchHoldDuration,
                            switchPause: quadStretchSwitchPause
                        )
                        .frame(width: 320, height: 390)

                        if t < quadStretchCountdownDuration {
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

                    if let secs = quadStretchRemainingCounter(for: t) {
                        Text("Noch \(secs) Sekunden")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(quadStretchCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(quadStretchBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if quadStretchShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalLegExerciseInfo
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
                                currentScreen = .nextLegExerciseInfo
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalLegExerciseInfo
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

    private var finalLegExerciseInfoView: some View {
        ZStack {
            bg.ignoresSafeArea()

            BeineExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Letzte Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Fußgelenke kreisen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))

                BeineSpeechBubble(text: "Perfekt.\nJetzt kommt noch die letzte Übung.\nWollen wir starten?")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .quadStretchExercise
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
                            currentScreen = .ankleCircleExercise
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

    private var ankleCircleExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                BeineExerciseLightBeam(
                    color: blue,
                    rotation: ankleCircleLightRotation(for: t),
                    opacity: ankleCircleLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(ankleCircleTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if ankleCircleShowCompletionBubble(for: t) {
                            BeineSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                                .offset(x: -8, y: -180)
                        }

                        AnkleCircleExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: ankleCircleCountdownDuration,
                            leftRounds: ankleCircleLeftRounds,
                            rightRounds: ankleCircleRightRounds,
                            secondsPerCircle: ankleCircleSecondsPerCircle,
                            pauseBetweenSides: ankleCirclePauseBetweenSides
                        )
                        .frame(width: 320, height: 390)

                        if t < ankleCircleCountdownDuration {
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

                    if let reps = ankleCircleRepetitionCounter(for: t) {
                        Text("Noch \(reps) Wiederholungen")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(ankleCircleCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(ankleCircleBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if ankleCircleShowCompletionBubble(for: t) {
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
                                currentScreen = .finalLegExerciseInfo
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

            BeineExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Paket abgeschlossen")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                BeineSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                    .padding(.horizontal, 24)

                VStack(spacing: 14) {
                    Button {
                        resetTiming()
                        currentScreen = .introAndKneeLift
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
                        currentScreen = .home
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
        .padding(.top, 20)
    }

    private func bottomExerciseControls(
        backAction: @escaping () -> Void,
        restartAction: @escaping () -> Void,
        skipAction: @escaping () -> Void
    ) -> some View {
        ZStack {
            VStack {
                Spacer()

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
                .padding(.bottom, 50)
            }

            VStack {
                Spacer()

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
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 2)
            }

            VStack {
                Spacer()

                HStack {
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
                .padding(.bottom, 2)
            }
        }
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

    private func cancelToHome() {
        resetTiming()
        currentScreen = .home
    }

    private func resetTiming() {
        sceneStart = Date()
        isPaused = false
        pauseDate = nil
        totalPausedTime = 0
    }

    // MARK: Intro Helpers

    private func introBubbleText(for t: Double) -> String? {
        if t >= firstBubbleStart && t < firstBubbleEnd {
            return "Ich hoffe, es geht dir gut.\nSchritt für Schritt schaffen wir es\nauch heute durch diese Übungen."
        }

        if t >= secondBubbleStart && t < secondBubbleEnd {
            return "Deine Beine tragen dich\ndurch so viele Situationen.\nSei ihnen nicht böse,\nwenn sie auch mal eine Pause brauchen."
        }

        if kneeLiftShowCompletionBubble(for: t) {
            return "Das hast du richtig gut gemacht.\nDeine Beine fühlen sich\njetzt schon lockerer an."
        }

        return nil
    }

    private func introCountdownText(for t: Double) -> String? {
        if t < countdownStart || t >= countdownEnd { return nil }
        let local = t - countdownStart
        if local < 1 { return "3" }
        if local < 2 { return "2" }
        return "1"
    }

    private func introTopStatus(for t: Double) -> String {
        if t >= kneeLiftCountdownDuration {
            return kneeLiftShowCompletionBubble(for: t) ? "Fertig" : "Knie heben"
        }
        return ""
    }

    private func introBottomText(for t: Double) -> String {
        if t >= countdownStart && t < countdownEnd {
            return "Bewegungsübung startet"
        }
        if t >= kneeLiftCountdownDuration {
            return kneeLiftBottomText(for: t)
        }
        return ""
    }

    private func introLightRotation(for t: Double) -> Double {
        if t < enterStart { return -18 }

        if t >= stumbleStart && t < stumbleEnd {
            let local = t - stumbleStart
            return -18 + sin(local * 6.0) * 16
        }

        return -18
    }

    private func introLightOpacity(for t: Double) -> Double {
        if t >= stumbleStart && t < stumbleEnd { return 0.20 }
        if t >= countdownStart { return 0.16 }
        return 0.10
    }

    // MARK: Übung 1 Helpers

    private func kneeLiftLeftTotal() -> Double {
        Double(kneeLiftLeftRounds) * kneeLiftSecondsPerRep
    }

    private func kneeLiftRightStart() -> Double {
        kneeLiftCountdownDuration + kneeLiftLeftTotal() + kneeLiftPauseBetweenSides
    }

    private func kneeLiftRightTotal() -> Double {
        Double(kneeLiftRightRounds) * kneeLiftSecondsPerRep
    }

    private func kneeLiftExerciseEnd() -> Double {
        kneeLiftRightStart() + kneeLiftRightTotal()
    }

    private func kneeLiftShowCompletionBubble(for t: Double) -> Bool {
        t >= kneeLiftExerciseEnd()
    }

    private func kneeLiftBottomText(for t: Double) -> String {
        let leftEnd = kneeLiftCountdownDuration + kneeLiftLeftTotal()
        let rightStart = kneeLiftRightStart()
        let end = kneeLiftExerciseEnd()

        if t >= kneeLiftCountdownDuration && t < leftEnd {
            return "\(kneeLiftLeftRounds)x linkes Knie heben"
        }

        if t >= leftEnd && t < rightStart {
            return "Kurze Pause"
        }

        if t >= rightStart && t < end {
            return "\(kneeLiftRightRounds)x rechtes Knie heben"
        }

        if t >= end {
            return "Gut gemacht"
        }

        return ""
    }

    private func kneeLiftRepetitionCounter(for t: Double) -> Int? {
        let leftEnd = kneeLiftCountdownDuration + kneeLiftLeftTotal()
        let rightStart = kneeLiftRightStart()
        let rightEnd = kneeLiftExerciseEnd()

        if t >= kneeLiftCountdownDuration && t < leftEnd {
            let local = t - kneeLiftCountdownDuration
            let completed = Int(floor(local / kneeLiftSecondsPerRep))
            return max(kneeLiftLeftRounds - completed, 1)
        }

        if t >= rightStart && t < rightEnd {
            let local = t - rightStart
            let completed = Int(floor(local / kneeLiftSecondsPerRep))
            return max(kneeLiftRightRounds - completed, 1)
        }

        return nil
    }

    private func kneeLiftCounterPulse(for t: Double) -> CGFloat {
        let leftEnd = kneeLiftCountdownDuration + kneeLiftLeftTotal()
        let rightStart = kneeLiftRightStart()
        let rightEnd = kneeLiftExerciseEnd()

        func pulse(local: Double) -> CGFloat {
            let frac = local.truncatingRemainder(dividingBy: kneeLiftSecondsPerRep)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= kneeLiftCountdownDuration && t < leftEnd {
            return pulse(local: t - kneeLiftCountdownDuration)
        }

        if t >= rightStart && t < rightEnd {
            return pulse(local: t - rightStart)
        }

        return 1.0
    }

    // MARK: Übung 2 Helpers

    private func quadStretchLeftStart() -> Double { quadStretchCountdownDuration }
    private func quadStretchLeftEnd() -> Double { quadStretchLeftStart() + quadStretchHoldDuration }
    private func quadStretchMiddleEnd() -> Double { quadStretchLeftEnd() + quadStretchSwitchPause }
    private func quadStretchRightEnd() -> Double { quadStretchMiddleEnd() + quadStretchHoldDuration }
    private func quadStretchFinalEnd() -> Double { quadStretchRightEnd() + quadStretchSwitchPause }

    private func quadStretchShowCompletionBubble(for t: Double) -> Bool {
        t >= quadStretchFinalEnd()
    }

    private func quadStretchTopStatus(for t: Double) -> String {
        if t < quadStretchCountdownDuration { return "Bein nach hinten dehnen" }
        return quadStretchShowCompletionBubble(for: t) ? "Fertig" : "Bein nach hinten dehnen"
    }

    private func quadStretchBottomText(for t: Double) -> String {
        if t < quadStretchCountdownDuration {
            return "Bewegungsübung startet"
        }
        if t >= quadStretchLeftStart() && t < quadStretchLeftEnd() {
            return "10 Sekunden links halten"
        }
        if t >= quadStretchLeftEnd() && t < quadStretchMiddleEnd() {
            return "Seite wechseln"
        }
        if t >= quadStretchMiddleEnd() && t < quadStretchRightEnd() {
            return "10 Sekunden rechts halten"
        }
        if t >= quadStretchRightEnd() && t < quadStretchFinalEnd() {
            return "Kurz lösen"
        }
        if t >= quadStretchFinalEnd() {
            return "Gut gemacht"
        }
        return ""
    }

    private func quadStretchRemainingCounter(for t: Double) -> Int? {
        if t >= quadStretchLeftStart() && t < quadStretchLeftEnd() {
            return max(1, Int(ceil(quadStretchLeftEnd() - t)))
        }
        if t >= quadStretchMiddleEnd() && t < quadStretchRightEnd() {
            return max(1, Int(ceil(quadStretchRightEnd() - t)))
        }
        return nil
    }

    private func quadStretchCounterPulse(for t: Double) -> CGFloat {
        if t >= quadStretchLeftStart() && t < quadStretchLeftEnd() {
            let frac = (quadStretchLeftEnd() - t).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= quadStretchMiddleEnd() && t < quadStretchRightEnd() {
            let frac = (quadStretchRightEnd() - t).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        return 1.0
    }

    private func quadStretchLightRotation(for t: Double) -> Double {
        if t < quadStretchCountdownDuration { return -18 }
        if t >= quadStretchLeftStart() && t < quadStretchLeftEnd() { return -28 }
        if t >= quadStretchLeftEnd() && t < quadStretchMiddleEnd() { return -18 }
        if t >= quadStretchMiddleEnd() && t < quadStretchRightEnd() { return -8 }
        if t >= quadStretchRightEnd() && t < quadStretchFinalEnd() { return -18 }
        return -18
    }

    private func quadStretchLightOpacity(for t: Double) -> Double {
        if t < quadStretchCountdownDuration { return 0.10 }
        if t >= quadStretchLeftStart() && t < quadStretchLeftEnd() { return 0.22 }
        if t >= quadStretchMiddleEnd() && t < quadStretchRightEnd() { return 0.22 }
        return 0.10
    }

    // MARK: Übung 3 Helpers

    private func ankleCircleLeftTotal() -> Double {
        Double(ankleCircleLeftRounds) * ankleCircleSecondsPerCircle
    }

    private func ankleCircleRightStart() -> Double {
        ankleCircleCountdownDuration + ankleCircleLeftTotal() + ankleCirclePauseBetweenSides
    }

    private func ankleCircleRightTotal() -> Double {
        Double(ankleCircleRightRounds) * ankleCircleSecondsPerCircle
    }

    private func ankleCircleExerciseEnd() -> Double {
        ankleCircleRightStart() + ankleCircleRightTotal()
    }

    private func ankleCircleShowCompletionBubble(for t: Double) -> Bool {
        t >= ankleCircleExerciseEnd()
    }

    private func ankleCircleTopStatus(for t: Double) -> String {
        if t < ankleCircleCountdownDuration { return "Fußgelenke kreisen" }
        return ankleCircleShowCompletionBubble(for: t) ? "Fertig" : "Fußgelenke kreisen"
    }

    private func ankleCircleBottomText(for t: Double) -> String {
        let leftEnd = ankleCircleCountdownDuration + ankleCircleLeftTotal()
        let rightStart = ankleCircleRightStart()
        let end = ankleCircleExerciseEnd()

        if t < ankleCircleCountdownDuration {
            return "Bewegungsübung startet"
        }

        if t >= ankleCircleCountdownDuration && t < leftEnd {
            return "\(ankleCircleLeftRounds)x links kreisen"
        }

        if t >= leftEnd && t < rightStart {
            return "Kurze Pause"
        }

        if t >= rightStart && t < end {
            return "\(ankleCircleRightRounds)x rechts kreisen"
        }

        if t >= end {
            return "Gut gemacht"
        }

        return ""
    }

    private func ankleCircleRepetitionCounter(for t: Double) -> Int? {
        let leftEnd = ankleCircleCountdownDuration + ankleCircleLeftTotal()
        let rightStart = ankleCircleRightStart()
        let rightEnd = ankleCircleExerciseEnd()

        if t >= ankleCircleCountdownDuration && t < leftEnd {
            let local = t - ankleCircleCountdownDuration
            let completed = Int(floor(local / ankleCircleSecondsPerCircle))
            return max(ankleCircleLeftRounds - completed, 1)
        }

        if t >= rightStart && t < rightEnd {
            let local = t - rightStart
            let completed = Int(floor(local / ankleCircleSecondsPerCircle))
            return max(ankleCircleRightRounds - completed, 1)
        }

        return nil
    }

    private func ankleCircleCounterPulse(for t: Double) -> CGFloat {
        let leftEnd = ankleCircleCountdownDuration + ankleCircleLeftTotal()
        let rightStart = ankleCircleRightStart()
        let rightEnd = ankleCircleExerciseEnd()

        func pulse(local: Double) -> CGFloat {
            let frac = local.truncatingRemainder(dividingBy: ankleCircleSecondsPerCircle)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= ankleCircleCountdownDuration && t < leftEnd {
            return pulse(local: t - ankleCircleCountdownDuration)
        }

        if t >= rightStart && t < rightEnd {
            return pulse(local: t - rightStart)
        }

        return 1.0
    }

    private func ankleCircleLightRotation(for t: Double) -> Double {
        let leftEnd = ankleCircleCountdownDuration + ankleCircleLeftTotal()
        let rightStart = ankleCircleRightStart()
        let rightEnd = ankleCircleExerciseEnd()

        if t < ankleCircleCountdownDuration { return -18 }

        if t >= ankleCircleCountdownDuration && t < leftEnd {
            let local = t - ankleCircleCountdownDuration
            return -18 - (local / ankleCircleSecondsPerCircle) * 120
        }

        if t >= leftEnd && t < rightStart { return -18 }

        if t >= rightStart && t < rightEnd {
            let local = t - rightStart
            return -18 + (local / ankleCircleSecondsPerCircle) * 120
        }

        return -18
    }

    private func ankleCircleLightOpacity(for t: Double) -> Double {
        let leftEnd = ankleCircleCountdownDuration + ankleCircleLeftTotal()
        let rightStart = ankleCircleRightStart()
        let rightEnd = ankleCircleExerciseEnd()

        if t < ankleCircleCountdownDuration { return 0.10 }
        if t >= ankleCircleCountdownDuration && t < leftEnd { return 0.22 }
        if t >= leftEnd && t < rightStart { return 0.08 }
        if t >= rightStart && t < rightEnd { return 0.22 }
        return 0.10
    }
}

enum LegsScreenState {
    case home
    case introAndKneeLift
    case nextLegExerciseInfo
    case quadStretchExercise
    case finalLegExerciseInfo
    case ankleCircleExercise
    case packageOptions
}

struct BeinePeekHeadView: View {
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

struct LegsIntroCharacterScene: View {
    let elapsed: Double
    let color: Color
    let peekStart: Double
    let peekEnd: Double
    let retreatStart: Double
    let retreatEnd: Double
    let enterStart: Double
    let enterEnd: Double
    let stumbleStart: Double
    let stumbleEnd: Double

    var body: some View {
        ZStack {
            if elapsed < enterStart {
                BeinePeekHeadView(
                    color: color,
                    peekProgress: progress(elapsed, start: peekStart, end: peekEnd),
                    retreatProgress: progress(elapsed, start: retreatStart, end: retreatEnd)
                )
            } else {
                LegsIntroFigure(
                    color: color,
                    elapsed: elapsed,
                    enterStart: enterStart,
                    enterEnd: enterEnd,
                    stumbleStart: stumbleStart,
                    stumbleEnd: stumbleEnd
                )
            }
        }
    }

    private func progress(_ t: Double, start: Double, end: Double) -> Double {
        let raw = (t - start) / (end - start)
        return min(max(raw, 0), 1)
    }
}

struct LegsIntroFigure: View {
    let color: Color
    let elapsed: Double
    let enterStart: Double
    let enterEnd: Double
    let stumbleStart: Double
    let stumbleEnd: Double

    var body: some View {
        let enterProgress = smooth(clamp((elapsed - enterStart) / (enterEnd - enterStart)))
        let baseX = lerp(-240, 0, enterProgress)

        let walkingTime = max(0, elapsed - enterStart)
        let walkingNow = elapsed < stumbleStart
        let swing = walkingNow ? sin(walkingTime * 4.3) : 0.0
        let bob = walkingNow ? abs(sin(walkingTime * 4.3)) * 8 : 0.0

        let stumble = stumbleAmount(elapsed: elapsed)
        let bodyRotation = stumble * 18
        let bodyYOffset = abs(stumble) * 12

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 160, y: 124))
                path.addLine(to: CGPoint(x: 160, y: 220))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 116 + swing * 10, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 204 - swing * 10, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: 130 - swing * 18, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: 190 + swing * 18, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: 160, y: 88)
        }
        .rotationEffect(.degrees(bodyRotation))
        .offset(x: baseX, y: bob + bodyYOffset)
    }

    private func stumbleAmount(elapsed: Double) -> Double {
        if elapsed < stumbleStart || elapsed > stumbleEnd { return 0 }
        let local = (elapsed - stumbleStart) / (stumbleEnd - stumbleStart)
        return sin(local * .pi * 2.1) * (1 - local) * 1.1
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

struct KneeLiftExerciseFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let leftRounds: Int
    let rightRounds: Int
    let secondsPerRep: Double
    let pauseBetweenSides: Double

    var body: some View {
        let leftTotal = Double(leftRounds) * secondsPerRep
        let rightStart = countdownDuration + leftTotal + pauseBetweenSides
        let rightTotal = Double(rightRounds) * secondsPerRep

        let pose = kneeLiftPose(
            elapsed: elapsed,
            countdownDuration: countdownDuration,
            leftTotal: leftTotal,
            rightStart: rightStart,
            rightTotal: rightTotal
        )

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 160, y: 124))
                path.addLine(to: CGPoint(x: 160, y: 220))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 116, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 204, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: pose.standingLegX, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: pose.kneeX, y: pose.kneeY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.kneeX, y: pose.kneeY))
                path.addLine(to: CGPoint(x: pose.footX, y: pose.footY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: 160, y: 88)
        }
    }

    private func kneeLiftPose(
        elapsed: Double,
        countdownDuration: Double,
        leftTotal: Double,
        rightStart: Double,
        rightTotal: Double
    ) -> (standingLegX: CGFloat, kneeX: CGFloat, kneeY: CGFloat, footX: CGFloat, footY: CGFloat) {
        if elapsed < countdownDuration {
            return (130, 190, 260, 210, 300)
        }

        if elapsed < countdownDuration + leftTotal {
            let local = elapsed - countdownDuration
            let phase = sin((local / secondsPerRep) * .pi)
            return (
                190,
                126 - CGFloat(phase * 6),
                250 - CGFloat(phase * 34),
                112 - CGFloat(phase * 6),
                292 - CGFloat(phase * 18)
            )
        }

        if elapsed < rightStart {
            return (130, 190, 260, 210, 300)
        }

        if elapsed < rightStart + rightTotal {
            let local = elapsed - rightStart
            let phase = sin((local / secondsPerRep) * .pi)
            return (
                130,
                194 + CGFloat(phase * 6),
                250 - CGFloat(phase * 34),
                208 + CGFloat(phase * 6),
                292 - CGFloat(phase * 18)
            )
        }

        return (130, 190, 260, 210, 300)
    }
}

struct QuadStretchExerciseFigure: View {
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

        let pose = quadPose(
            elapsed: elapsed,
            leftStart: leftStart,
            leftEnd: leftEnd,
            middleEnd: middleEnd,
            rightEnd: rightEnd,
            finalEnd: finalEnd
        )

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 160, y: 124))
                path.addLine(to: CGPoint(x: 160, y: 220))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 116, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 204, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: pose.standingLegX, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: pose.kneeX, y: pose.kneeY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: pose.kneeX, y: pose.kneeY))
                path.addLine(to: CGPoint(x: pose.footX, y: pose.footY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: 160, y: 88)
        }
    }

    private func quadPose(
        elapsed: Double,
        leftStart: Double,
        leftEnd: Double,
        middleEnd: Double,
        rightEnd: Double,
        finalEnd: Double
    ) -> (standingLegX: CGFloat, kneeX: CGFloat, kneeY: CGFloat, footX: CGFloat, footY: CGFloat) {
        if elapsed < countdownDuration ||
            (elapsed >= leftEnd && elapsed < middleEnd) ||
            (elapsed >= rightEnd && elapsed < finalEnd) {
            return (130, 190, 260, 210, 300)
        }

        if elapsed >= leftStart && elapsed < leftEnd {
            return (190, 130, 258, 156, 208)
        }

        if elapsed >= middleEnd && elapsed < rightEnd {
            return (130, 190, 258, 164, 208)
        }

        return (130, 190, 260, 210, 300)
    }
}

struct AnkleCircleExerciseFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let leftRounds: Int
    let rightRounds: Int
    let secondsPerCircle: Double
    let pauseBetweenSides: Double

    var body: some View {
        let leftTotal = Double(leftRounds) * secondsPerCircle
        let rightStart = countdownDuration + leftTotal + pauseBetweenSides
        let rightTotal = Double(rightRounds) * secondsPerCircle

        let orbit = ankleOrbit(
            elapsed: elapsed,
            countdownDuration: countdownDuration,
            leftTotal: leftTotal,
            rightStart: rightStart,
            rightTotal: rightTotal
        )

        let isLeft = elapsed >= countdownDuration && elapsed < countdownDuration + leftTotal
        let isRight = elapsed >= rightStart && elapsed < rightStart + rightTotal

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 160, y: 124))
                path.addLine(to: CGPoint(x: 160, y: 220))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 116, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 204, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: 130, y: 280))
                path.addLine(to: CGPoint(
                    x: isLeft ? 130 + orbit.width : 130,
                    y: isLeft ? 300 + orbit.height : 300
                ))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: 190, y: 280))
                path.addLine(to: CGPoint(
                    x: isRight ? 190 + orbit.width : 190,
                    y: isRight ? 300 + orbit.height : 300
                ))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: 160, y: 88)
        }
    }

    private func ankleOrbit(
        elapsed: Double,
        countdownDuration: Double,
        leftTotal: Double,
        rightStart: Double,
        rightTotal: Double
    ) -> CGSize {
        if elapsed < countdownDuration {
            return .zero
        }

        if elapsed < countdownDuration + leftTotal {
            let local = elapsed - countdownDuration
            let angle = -(local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 10, height: sin(angle) * 10)
        }

        if elapsed < rightStart {
            return .zero
        }

        if elapsed < rightStart + rightTotal {
            let local = elapsed - rightStart
            let angle = (local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 10, height: sin(angle) * 10)
        }

        return .zero
    }
}

struct BeineSpeechBubble: View {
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

            BeineBubbleTail()
                .fill(Color.white)
                .frame(width: 28, height: 16)
                .offset(x: 28, y: -2)
        }
    }
}

struct BeineBubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

struct BeineExerciseLightBeam: View {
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
    BeinePaketView(onNext: {})
}

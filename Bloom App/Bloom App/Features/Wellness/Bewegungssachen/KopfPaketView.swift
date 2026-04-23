//Code 1

import SwiftUI

struct KopfPaketView: View {
    let onNext: () -> Void

    @State private var sceneStart = Date()
    @State private var currentScreen: ScreenState = .headExercise

    @State private var isPaused = false
    @State private var pauseDate: Date? = nil
    @State private var totalPausedTime: TimeInterval = 0

    private let blue = Color(red: 47/255, green: 138/255, blue: 177/255)
    private let bg = Color(red: 10/255, green: 20/255, blue: 40/255)

    private let peekStart = 0.0
    private let peekEnd = 2.8

    private let firstBubbleStart = 0.8
    private let firstBubbleEnd = 5.2

    private let retreatStart = 5.2
    private let retreatEnd = 6.3

    private let enterStart = 6.3
    private let enterEnd = 10.8

    private let stumbleStart = 10.8
    private let stumbleEnd = 11.4

    private let fallBubbleStart = 11.4
    private let fallBubbleEnd = 14.4

    private let recoverStart = 14.4
    private let recoverEnd = 15.8

    private let secondBubbleStart = 16.0
    private let secondBubbleEnd = 18.3

    private let countdownStart = 18.8
    private let countdownEnd = 21.8

    private let startTextStart = 21.8
    private let exerciseStart = 22.6

    private let clockwiseRounds = 5
    private let counterClockwiseRounds = 5
    private let secondsPerCircle = 6.0
    private let pauseBetweenDirections = 3.0

    private let shoulderCountdownDuration = 3.0
    private let shoulderForwardRounds = 10
    private let shoulderBackwardRounds = 10
    private let shoulderSecondsPerCircle = 3.2
    private let shoulderPauseBetweenDirections = 2.0

    private let neckCountdownDuration = 3.0
    private let neckHoldDuration = 10.0
    private let neckMiddlePause = 2.0

    var body: some View {
        switch currentScreen {
        case .headExercise:
            headExerciseView
        case .nextExerciseInfo:
            nextExerciseInfoView
        case .shoulderExercise:
            shoulderExerciseView
        case .finalExerciseInfo:
            finalExerciseInfoView
        case .neckExercise:
            neckExerciseView
        case .packageOptions:
            packageOptionsView
        case .nextPackagePlaceholder:
            nextPackagePlaceholderView
        }
    }

    private var headExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg
                    .ignoresSafeArea()

                KopfExerciseLightBeam(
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

                   
                    ZStack {
                        if let bubble = bubbleText(for: t) {
                            KopfSpeechBubble(text: bubble)
                                .offset(x: -8, y: -175)
                        }

                        CharacterScene(
                            elapsed: t,
                            color: blue,
                            peekStart: peekStart,
                            peekEnd: peekEnd,
                            retreatStart: retreatStart,
                            retreatEnd: retreatEnd,
                            enterStart: enterStart,
                            enterEnd: enterEnd,
                            stumbleStart: stumbleStart,
                            stumbleEnd: stumbleEnd,
                            recoverStart: recoverStart,
                            recoverEnd: recoverEnd,
                            exerciseStart: exerciseStart,
                            clockwiseRounds: clockwiseRounds,
                            counterClockwiseRounds: counterClockwiseRounds,
                            secondsPerCircle: secondsPerCircle,
                            pauseBetweenDirections: pauseBetweenDirections
                        )
                        .frame(width: 320, height: 390)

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

                    if let reps = repetitionCounter(for: t) {
                        Text("Noch \(reps) Wiederholungen")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(counterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(bottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if showCompletionBubble(for: t) {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextExerciseInfo
                            }
                        }) {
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
                                currentScreen = .headExercise
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextExerciseInfo
                            }
                        )
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            resetTiming()
        }
    }

    private var nextExerciseInfoView: some View {
        ZStack {
            bg
                .ignoresSafeArea()

            KopfExerciseLightBeam(
                color: blue,
                rotation: -18,
                opacity: 0.10
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Nächste Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Schulter kreisen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))

                KopfSpeechBubble(text: "Das hast du toll gemacht.\nWenn du bereit bist,\nstarten wir mit der nächsten Übung.")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .headExercise
                        }
                    }) {
                        Text("Zurück")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.12))
                            )
                    }

                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .shoulderExercise
                        }
                    }) {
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

    private var shoulderExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg
                    .ignoresSafeArea()

                KopfExerciseLightBeam(
                    color: blue,
                    rotation: shoulderLightRotation(for: t),
                    opacity: shoulderLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(shoulderTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if shoulderShowCompletionBubble(for: t) {
                            KopfSpeechBubble(text: "Das war super.\nDu machst das richtig gut.\nJetzt kommt noch eine letzte Übung.\nBist du bereit?")
                                .offset(x: -8, y: -175)
                        }

                        ShoulderExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: shoulderCountdownDuration,
                            forwardRounds: shoulderForwardRounds,
                            backwardRounds: shoulderBackwardRounds,
                            secondsPerCircle: shoulderSecondsPerCircle,
                            pauseBetweenDirections: shoulderPauseBetweenDirections
                        )
                        .frame(width: 320, height: 390)

                        if t < shoulderCountdownDuration {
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

                    if let reps = shoulderRepetitionCounter(for: t) {
                        Text("Noch \(reps) Wiederholungen")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(shoulderCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(shoulderBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if shoulderShowCompletionBubble(for: t) {
                        HStack(spacing: 16) {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    resetTiming()
                                    currentScreen = .nextExerciseInfo
                                }
                            }) {
                                Text("Zurück")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(width: 140, height: 52)
                                    .background(
                                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                                            .fill(Color.white.opacity(0.12))
                                    )
                            }

                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    resetTiming()
                                    currentScreen = .finalExerciseInfo
                                }
                            }) {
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
                        .padding(.top, 12)
                    } else {
                        bottomExerciseControls(
                            backAction: {
                                resetTiming()
                                currentScreen = .nextExerciseInfo
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalExerciseInfo
                            }
                        )
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            resetTiming()
        }
    }

    private var finalExerciseInfoView: some View {
        ZStack {
            bg
                .ignoresSafeArea()

            KopfExerciseLightBeam(
                color: blue,
                rotation: -18,
                opacity: 0.10
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Letzte Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Nacken dehnen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))

                KopfSpeechBubble(text: "Das war super.\nDu machst das richtig gut.\nJetzt kommt noch eine letzte Übung.\nBist du bereit?")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .shoulderExercise
                        }
                    }) {
                        Text("Zurück")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.12))
                            )
                    }

                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .neckExercise
                        }
                    }) {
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

    private var neckExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg
                    .ignoresSafeArea()

                KopfExerciseLightBeam(
                    color: blue,
                    rotation: neckLightRotation(for: t),
                    opacity: neckLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 12)

                    Text(neckTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if neckShowCompletionBubble(for: t) {
                            KopfSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                                .offset(x: -8, y: -175)
                        }

                        NeckStretchFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: neckCountdownDuration,
                            holdDuration: neckHoldDuration,
                            middlePause: neckMiddlePause
                        )
                        .frame(width: 320, height: 390)

                        if t < neckCountdownDuration {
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

                    if let secs = neckRemainingCounter(for: t) {
                        Text("Noch \(secs) Sekunden")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(neckCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(neckBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if neckShowCompletionBubble(for: t) {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .packageOptions
                            }
                        }) {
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
                                currentScreen = .finalExerciseInfo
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
        .onAppear {
            resetTiming()
        }
    }

    private var packageOptionsView: some View {
        ZStack {
            bg
                .ignoresSafeArea()

            KopfExerciseLightBeam(
                color: blue,
                rotation: -18,
                opacity: 0.10
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Paket abgeschlossen")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                KopfSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                    .padding(.horizontal, 24)

                VStack(spacing: 14) {
                    Button(action: {
                        resetTiming()
                        currentScreen = .headExercise
                    }) {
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

                    Button(action: {
                        onNext()
                    }) {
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

                    Button(action: {
                        resetTiming()
                        currentScreen = .headExercise
                    }) {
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

    private var nextPackagePlaceholderView: some View {
        ZStack {
            bg
                .ignoresSafeArea()

            KopfExerciseLightBeam(
                color: blue,
                rotation: -18,
                opacity: 0.10
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Nächstes Paket")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                KopfSpeechBubble(text: "Hier kannst du später\ndas nächste Paket einbauen.")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button(action: {
                        currentScreen = .packageOptions
                    }) {
                        Text("Zurück")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 140, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .fill(Color.white.opacity(0.12))
                            )
                    }

                    Button(action: {
                        resetTiming()
                        currentScreen = .headExercise
                    }) {
                        Text("Startseite")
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
        GeometryReader { geo in
            let safeBottom = geo.safeAreaInsets.bottom

            ZStack {
                // NEU Button (mittig unten)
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
                    .padding(.bottom, safeBottom + 20)
                }

                // ZURÜCK (links)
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
                    .padding(.bottom, safeBottom + 8)
                }

                // ÜBERSPRINGEN (rechts)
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
                    .padding(.bottom, safeBottom + 8)
                }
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

    private func cancelToStart() {
        resetTiming()
        currentScreen = .headExercise
    }

    private func resetTiming() {
        sceneStart = Date()
        isPaused = false
        pauseDate = nil
        totalPausedTime = 0
    }

    private func totalExerciseEnd() -> Double {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle
        return ccwStart + ccwTotal
    }

    private func showCompletionBubble(for t: Double) -> Bool {
        t >= totalExerciseEnd()
    }

    private func bubbleText(for t: Double) -> String? {
        if t >= firstBubbleStart && t < firstBubbleEnd {
            return "Hey …\ngeht es dir gut?\nKann ich dir helfen?"
        }
        if t >= fallBubbleStart && t < fallBubbleEnd {
            return "Auch wenn man fällt,\nist es wichtig,\nwieder aufzustehen."
        }
        if t >= secondBubbleStart && t < secondBubbleEnd {
            return "Komm.\nWir schaffen das gemeinsam.\nLass uns starten."
        }
        if showCompletionBubble(for: t) {
            return "Das hast du toll gemacht.\nWenn du bereit bist,\nstarten wir mit der nächsten Übung."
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
        if showCompletionBubble(for: t) {
            return "Fertig"
        }
        if t >= exerciseStart {
            return "Kopf kreisen"
        }
        return ""
    }

    private func bottomText(for t: Double) -> String {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle
        let end = ccwStart + ccwTotal

        if t >= startTextStart && t < exerciseStart {
            return "Bewegungsübung startet"
        }

        if t >= exerciseStart && t < exerciseStart + cwTotal {
            return "\(clockwiseRounds)x im Uhrzeigersinn"
        }

        if t >= exerciseStart + cwTotal && t < ccwStart {
            return "Kurze Pause"
        }

        if t >= ccwStart && t < end {
            return "\(counterClockwiseRounds)x gegen den Uhrzeigersinn"
        }

        if t >= end {
            return "Gut gemacht"
        }

        return ""
    }

    private func repetitionCounter(for t: Double) -> Int? {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle

        if t >= exerciseStart && t < exerciseStart + cwTotal {
            let local = t - exerciseStart
            let completed = Int(floor(local / secondsPerCircle))
            return max(clockwiseRounds - completed, 1)
        }

        if t >= ccwStart && t < ccwStart + ccwTotal {
            let local = t - ccwStart
            let completed = Int(floor(local / secondsPerCircle))
            return max(counterClockwiseRounds - completed, 1)
        }

        return nil
    }

    private func counterPulse(for t: Double) -> CGFloat {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle

        func pulse(local: Double) -> CGFloat {
            let frac = local.truncatingRemainder(dividingBy: secondsPerCircle)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= exerciseStart && t < exerciseStart + cwTotal {
            return pulse(local: t - exerciseStart)
        }

        if t >= ccwStart && t < ccwStart + ccwTotal {
            return pulse(local: t - ccwStart)
        }

        return 1.0
    }

    private func lightRotation(for t: Double) -> Double {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle

        if t < exerciseStart {
            return -18
        }

        if t >= exerciseStart && t < exerciseStart + cwTotal {
            let local = t - exerciseStart
            return -18 - (local / secondsPerCircle) * 180
        }

        if t >= exerciseStart + cwTotal && t < ccwStart {
            return -18
        }

        if t >= ccwStart && t < ccwStart + ccwTotal {
            let local = t - ccwStart
            return -18 + (local / secondsPerCircle) * 180
        }

        return -18
    }

    private func lightOpacity(for t: Double) -> Double {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle

        if t < exerciseStart {
            return 0.10
        }

        if t >= exerciseStart && t < exerciseStart + cwTotal {
            return 0.22
        }

        if t >= exerciseStart + cwTotal && t < ccwStart {
            return 0.08
        }

        if t >= ccwStart && t < ccwStart + ccwTotal {
            return 0.22
        }

        return 0.10
    }

    private func shoulderForwardTotal() -> Double {
        Double(shoulderForwardRounds) * shoulderSecondsPerCircle
    }

    private func shoulderBackwardStart() -> Double {
        shoulderCountdownDuration + shoulderForwardTotal() + shoulderPauseBetweenDirections
    }

    private func shoulderBackwardTotal() -> Double {
        Double(shoulderBackwardRounds) * shoulderSecondsPerCircle
    }

    private func shoulderExerciseEnd() -> Double {
        shoulderBackwardStart() + shoulderBackwardTotal()
    }

    private func shoulderShowCompletionBubble(for t: Double) -> Bool {
        t >= shoulderExerciseEnd()
    }

    private func shoulderTopStatus(for t: Double) -> String {
        if t < shoulderCountdownDuration {
            return "Schulter kreisen"
        }
        if shoulderShowCompletionBubble(for: t) {
            return "Fertig"
        }
        return "Schulter kreisen"
    }

    private func shoulderBottomText(for t: Double) -> String {
        if t < shoulderCountdownDuration {
            return "Bewegungsübung startet"
        }

        let forwardEnd = shoulderCountdownDuration + shoulderForwardTotal()
        let backwardStart = shoulderBackwardStart()
        let end = shoulderExerciseEnd()

        if t >= shoulderCountdownDuration && t < forwardEnd {
            return "\(shoulderForwardRounds)x nach hinten"
        }

        if t >= forwardEnd && t < backwardStart {
            return "Kurze Pause"
        }

        if t >= backwardStart && t < end {
            return "\(shoulderBackwardRounds)x nach vorne"
        }

        if t >= end {
            return "Gut gemacht"
        }

        return ""
    }

    private func shoulderRepetitionCounter(for t: Double) -> Int? {
        let forwardEnd = shoulderCountdownDuration + shoulderForwardTotal()
        let backwardStart = shoulderBackwardStart()
        let backwardEnd = shoulderExerciseEnd()

        if t >= shoulderCountdownDuration && t < forwardEnd {
            let local = t - shoulderCountdownDuration
            let completed = Int(floor(local / shoulderSecondsPerCircle))
            return max(shoulderForwardRounds - completed, 1)
        }

        if t >= backwardStart && t < backwardEnd {
            let local = t - backwardStart
            let completed = Int(floor(local / shoulderSecondsPerCircle))
            return max(shoulderBackwardRounds - completed, 1)
        }

        return nil
    }

    private func shoulderCounterPulse(for t: Double) -> CGFloat {
        let forwardEnd = shoulderCountdownDuration + shoulderForwardTotal()
        let backwardStart = shoulderBackwardStart()
        let backwardEnd = shoulderExerciseEnd()

        func pulse(local: Double) -> CGFloat {
            let frac = local.truncatingRemainder(dividingBy: shoulderSecondsPerCircle)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= shoulderCountdownDuration && t < forwardEnd {
            return pulse(local: t - shoulderCountdownDuration)
        }

        if t >= backwardStart && t < backwardEnd {
            return pulse(local: t - backwardStart)
        }

        return 1.0
    }

    private func shoulderLightRotation(for t: Double) -> Double {
        let forwardEnd = shoulderCountdownDuration + shoulderForwardTotal()
        let backwardStart = shoulderBackwardStart()
        let backwardEnd = shoulderExerciseEnd()

        if t < shoulderCountdownDuration {
            return -18
        }

        if t >= shoulderCountdownDuration && t < forwardEnd {
            let local = t - shoulderCountdownDuration
            return -18 - (local / shoulderSecondsPerCircle) * 140
        }

        if t >= forwardEnd && t < backwardStart {
            return -18
        }

        if t >= backwardStart && t < backwardEnd {
            let local = t - backwardStart
            return -18 + (local / shoulderSecondsPerCircle) * 140
        }

        return -18
    }

    private func shoulderLightOpacity(for t: Double) -> Double {
        let forwardEnd = shoulderCountdownDuration + shoulderForwardTotal()
        let backwardStart = shoulderBackwardStart()
        let backwardEnd = shoulderExerciseEnd()

        if t < shoulderCountdownDuration {
            return 0.10
        }

        if t >= shoulderCountdownDuration && t < forwardEnd {
            return 0.22
        }

        if t >= forwardEnd && t < backwardStart {
            return 0.08
        }

        if t >= backwardStart && t < backwardEnd {
            return 0.22
        }

        return 0.10
    }

    private func neckLeftStart() -> Double { neckCountdownDuration }
    private func neckLeftEnd() -> Double { neckLeftStart() + neckHoldDuration }
    private func neckMiddleOneEnd() -> Double { neckLeftEnd() + neckMiddlePause }
    private func neckRightEnd() -> Double { neckMiddleOneEnd() + neckHoldDuration }
    private func neckFinalEnd() -> Double { neckRightEnd() + neckMiddlePause }

    private func neckShowCompletionBubble(for t: Double) -> Bool {
        t >= neckFinalEnd()
    }

    private func neckTopStatus(for t: Double) -> String {
        if t < neckCountdownDuration {
            return "Nacken dehnen"
        }
        if neckShowCompletionBubble(for: t) {
            return "Fertig"
        }
        return "Nacken dehnen"
    }

    private func neckBottomText(for t: Double) -> String {
        if t < neckCountdownDuration {
            return "Bewegungsübung startet"
        }
        if t >= neckLeftStart() && t < neckLeftEnd() {
            return "10 Sekunden links halten"
        }
        if t >= neckLeftEnd() && t < neckMiddleOneEnd() {
            return "Kurz zur Mitte"
        }
        if t >= neckMiddleOneEnd() && t < neckRightEnd() {
            return "10 Sekunden rechts halten"
        }
        if t >= neckRightEnd() && t < neckFinalEnd() {
            return "Kurz zur Mitte"
        }
        if t >= neckFinalEnd() {
            return "Gut gemacht"
        }
        return ""
    }

    private func neckRemainingCounter(for t: Double) -> Int? {
        if t >= neckLeftStart() && t < neckLeftEnd() {
            return max(1, Int(ceil(neckLeftEnd() - t)))
        }

        if t >= neckMiddleOneEnd() && t < neckRightEnd() {
            return max(1, Int(ceil(neckRightEnd() - t)))
        }

        return nil
    }

    private func neckCounterPulse(for t: Double) -> CGFloat {
        if t >= neckLeftStart() && t < neckLeftEnd() {
            let frac = (neckLeftEnd() - t).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= neckMiddleOneEnd() && t < neckRightEnd() {
            let frac = (neckRightEnd() - t).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        return 1.0
    }

    private func neckLightRotation(for t: Double) -> Double {
        if t < neckCountdownDuration {
            return -18
        }
        if t >= neckLeftStart() && t < neckLeftEnd() {
            return -34
        }
        if t >= neckLeftEnd() && t < neckMiddleOneEnd() {
            return -18
        }
        if t >= neckMiddleOneEnd() && t < neckRightEnd() {
            return 0
        }
        if t >= neckRightEnd() && t < neckFinalEnd() {
            return -18
        }
        return -18
    }

    private func neckLightOpacity(for t: Double) -> Double {
        if t < neckCountdownDuration {
            return 0.10
        }
        if t >= neckLeftStart() && t < neckLeftEnd() {
            return 0.22
        }
        if t >= neckMiddleOneEnd() && t < neckRightEnd() {
            return 0.22
        }
        return 0.10
    }
}

enum ScreenState {
    case headExercise
    case nextExerciseInfo
    case shoulderExercise
    case finalExerciseInfo
    case neckExercise
    case packageOptions
    case nextPackagePlaceholder
}

struct CharacterScene: View {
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
    let recoverStart: Double
    let recoverEnd: Double
    let exerciseStart: Double
    let clockwiseRounds: Int
    let counterClockwiseRounds: Int
    let secondsPerCircle: Double
    let pauseBetweenDirections: Double

    var body: some View {
        ZStack {
            if elapsed < enterStart {
                KopfPeekHeadView(
                    color: color,
                    peekProgress: progress(elapsed, start: peekStart, end: peekEnd),
                    retreatProgress: progress(elapsed, start: retreatStart, end: retreatEnd)
                )
            } else {
                FriendlyIntroAndExerciseFigure(
                    color: color,
                    elapsed: elapsed,
                    enterStart: enterStart,
                    enterEnd: enterEnd,
                    stumbleStart: stumbleStart,
                    stumbleEnd: stumbleEnd,
                    recoverStart: recoverStart,
                    recoverEnd: recoverEnd,
                    exerciseStart: exerciseStart,
                    clockwiseRounds: clockwiseRounds,
                    counterClockwiseRounds: counterClockwiseRounds,
                    secondsPerCircle: secondsPerCircle,
                    pauseBetweenDirections: pauseBetweenDirections
                )
            }
        }
    }

    private func progress(_ t: Double, start: Double, end: Double) -> Double {
        let raw = (t - start) / (end - start)
        return min(max(raw, 0), 1)
    }
}

struct KopfPeekHeadView: View {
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

struct FriendlyIntroAndExerciseFigure: View {
    let color: Color
    let elapsed: Double
    let enterStart: Double
    let enterEnd: Double
    let stumbleStart: Double
    let stumbleEnd: Double
    let recoverStart: Double
    let recoverEnd: Double
    let exerciseStart: Double
    let clockwiseRounds: Int
    let counterClockwiseRounds: Int
    let secondsPerCircle: Double
    let pauseBetweenDirections: Double

    var body: some View {
        let enterProgress = smooth(clamp((elapsed - enterStart) / (enterEnd - enterStart)))
        let baseX = lerp(-250, 0, enterProgress)

        let walkingTime = max(0, elapsed - enterStart)
        let walkingNow = elapsed < stumbleStart
        let swing = walkingNow ? sin(walkingTime * 4.7) : 0.0
        let bob = walkingNow ? abs(sin(walkingTime * 4.7)) * 10 : 0.0

        let introRotation = introRotationValue(elapsed: elapsed)
        let introYOffset = introYOffsetValue(elapsed: elapsed)

        let headOffset = headOrbitOffset(elapsed: elapsed)

        ZStack {
            figureBody(swing: swing)
                .rotationEffect(.degrees(introRotation))
                .offset(x: baseX, y: bob + introYOffset)

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .offset(
                    x: baseX + headOffset.width,
                    y: -92 + bob + introYOffset + headOffset.height
                )
        }
    }

    private func figureBody(swing: Double) -> some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 160, y: 120))
                path.addLine(to: CGPoint(x: 160, y: 220))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: 112 + swing * 20, y: 176 - abs(swing) * 4))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: 208 - swing * 20, y: 176 - abs(swing) * 4))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: 126 - swing * 22, y: 300 + abs(swing) * 5))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 220))
                path.addLine(to: CGPoint(x: 194 + swing * 22, y: 300 + abs(swing) * 5))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
        }
    }

    private func headOrbitOffset(elapsed: Double) -> CGSize {
        let cwTotal = Double(clockwiseRounds) * secondsPerCircle
        let ccwStart = exerciseStart + cwTotal + pauseBetweenDirections
        let ccwTotal = Double(counterClockwiseRounds) * secondsPerCircle

        if elapsed < exerciseStart {
            return .zero
        }

        if elapsed < exerciseStart + cwTotal {
            let local = elapsed - exerciseStart
            let angle = -(local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 26, height: sin(angle) * 26)
        }

        if elapsed < ccwStart {
            return .zero
        }

        if elapsed < ccwStart + ccwTotal {
            let local = elapsed - ccwStart
            let angle = (local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 26, height: sin(angle) * 26)
        }

        return .zero
    }

    private func introRotationValue(elapsed: Double) -> Double {
        if elapsed < stumbleStart {
            return 0
        }

        if elapsed < stumbleEnd {
            let t = (elapsed - stumbleStart) / (stumbleEnd - stumbleStart)
            return 68 * t
        }

        if elapsed < recoverStart {
            return 68
        }

        if elapsed < recoverEnd {
            let t = (elapsed - recoverStart) / (recoverEnd - recoverStart)
            return 68 * (1 - t)
        }

        return 0
    }

    private func introYOffsetValue(elapsed: Double) -> Double {
        if elapsed < stumbleStart {
            return 0
        }

        if elapsed < stumbleEnd {
            let t = (elapsed - stumbleStart) / (stumbleEnd - stumbleStart)
            return 34 * t
        }

        if elapsed < recoverStart {
            return 34
        }

        if elapsed < recoverEnd {
            let t = (elapsed - recoverStart) / (recoverEnd - recoverStart)
            return 34 * (1 - t)
        }

        return 0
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

struct ShoulderExerciseFigure: View {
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

        let orbit = shoulderOrbit(
            elapsed: elapsed,
            countdownDuration: countdownDuration,
            forwardTotal: forwardTotal,
            backwardStart: backwardStart,
            backwardTotal: backwardTotal
        )

        let headCenter = CGPoint(x: 160, y: 88)
        let bodyTop = CGPoint(x: 160, y: 120)
        let bodyBottom = CGPoint(x: 160, y: 220)

        let leftShoulder = CGPoint(x: 136 + orbit.width, y: 148 + orbit.height)
        let rightShoulder = CGPoint(x: 184 + orbit.width, y: 148 + orbit.height)

        let leftHand = CGPoint(x: 108 + orbit.width * 0.8, y: 182 + orbit.height * 0.8)
        let rightHand = CGPoint(x: 212 + orbit.width * 0.8, y: 182 + orbit.height * 0.8)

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
                .fill(color.opacity(0.18))
                .frame(width: 22, height: 22)
                .position(leftShoulder)

            Circle()
                .fill(color.opacity(0.18))
                .frame(width: 22, height: 22)
                .position(rightShoulder)

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(headCenter)
        }
    }

    private func shoulderOrbit(
        elapsed: Double,
        countdownDuration: Double,
        forwardTotal: Double,
        backwardStart: Double,
        backwardTotal: Double
    ) -> CGSize {
        if elapsed < countdownDuration {
            return .zero
        }

        if elapsed < countdownDuration + forwardTotal {
            let local = elapsed - countdownDuration
            let angle = -(local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 10, height: sin(angle) * 16)
        }

        if elapsed < backwardStart {
            return .zero
        }

        if elapsed < backwardStart + backwardTotal {
            let local = elapsed - backwardStart
            let angle = (local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 10, height: sin(angle) * 16)
        }

        return .zero
    }
}

struct NeckStretchFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let holdDuration: Double
    let middlePause: Double

    var body: some View {
        let leftStart = countdownDuration
        let leftEnd = leftStart + holdDuration
        let middleOneEnd = leftEnd + middlePause
        let rightEnd = middleOneEnd + holdDuration
        let finalEnd = rightEnd + middlePause

        let tilt = neckTilt(
            elapsed: elapsed,
            leftStart: leftStart,
            leftEnd: leftEnd,
            middleOneEnd: middleOneEnd,
            rightEnd: rightEnd,
            finalEnd: finalEnd
        )

        let headCenterX: CGFloat = 160 + CGFloat(tilt) * 0.55
        let headCenterY: CGFloat = 88
        let bodyTopX: CGFloat = 160
        let bodyTopY: CGFloat = 124
        let bodyBottomX: CGFloat = 160
        let bodyBottomY: CGFloat = 220

        let neckTopX: CGFloat = 160 + CGFloat(tilt) * 0.32
        let neckTopY: CGFloat = 116

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: bodyTopX, y: bodyTopY))
                path.addLine(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: 112, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 148))
                path.addLine(to: CGPoint(x: 208, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
                path.addLine(to: CGPoint(x: 126, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
                path.addLine(to: CGPoint(x: 194, y: 300))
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
                .rotationEffect(.degrees(tilt))
                .position(x: headCenterX, y: headCenterY)
        }
    }

    private func neckTilt(
        elapsed: Double,
        leftStart: Double,
        leftEnd: Double,
        middleOneEnd: Double,
        rightEnd: Double,
        finalEnd: Double
    ) -> Double {
        if elapsed < countdownDuration {
            return 0
        }

        if elapsed >= leftStart && elapsed < leftEnd {
            return -34
        }

        if elapsed >= leftEnd && elapsed < middleOneEnd {
            let p = (elapsed - leftEnd) / middlePause
            return -34 * (1 - p)
        }

        if elapsed >= middleOneEnd && elapsed < rightEnd {
            return 34
        }

        if elapsed >= rightEnd && elapsed < finalEnd {
            let p = (elapsed - rightEnd) / middlePause
            return 34 * (1 - p)
        }

        return 0
    }
}

struct KopfSpeechBubble: View {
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

            KopfBubbleTail()
                .fill(Color.white)
                .frame(width: 28, height: 16)
                .offset(x: 28, y: -2)
        }
    }
}

struct KopfBubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

struct KopfExerciseLightBeam: View {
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
    KopfPaketView(onNext: {})
}

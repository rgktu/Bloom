import SwiftUI

struct OberkoerperPaketView: View {
    let onNext: () -> Void

    @State private var sceneStart = Date()
    @State private var currentScreen: BodyScreenState = .introAndSideStretch

    @State private var isPaused = false
    @State private var pauseDate: Date? = nil
    @State private var totalPausedTime: TimeInterval = 0

    private let blue = Color(red: 47/255, green: 138/255, blue: 177/255)
    private let bg = Color(red: 10/255, green: 20/255, blue: 40/255)


    private let peekStart = 0.0
    private let peekEnd = 2.4
    private let firstBubbleStart = 0.8
    private let firstBubbleEnd = 5.2
    private let enterStart = 5.2
    private let enterEnd = 9.2
    private let wobbleStart = 9.2
    private let wobbleEnd = 12.2
    private let secondBubbleStart = 12.2
    private let secondBubbleEnd = 17.0
    private let countdownStart = 17.6
    private let countdownEnd = 20.6

    
    private let sideStretchCountdownDuration = 20.6
    private let sideStretchHoldDuration = 10.0
    private let sideStretchSwitchPause = 2.0


    private let backStretchCountdownDuration = 3.0
    private let backStretchHoldDuration = 12.0
    private let backStretchReleasePause = 3.0
    private let backStretchSecondHoldDuration = 12.0

    
    private let hipCircleCountdownDuration = 3.0
    private let hipCircleForwardRounds = 8
    private let hipCircleBackwardRounds = 8
    private let hipCircleSecondsPerCircle = 3.6
    private let hipCirclePauseBetweenDirections = 2.0

    var body: some View {
        switch currentScreen {
        case .introAndSideStretch:
            introAndSideStretchView
        case .nextBackExerciseInfo:
            nextBackExerciseInfoView
        case .backStretchExercise:
            backStretchExerciseView
        case .finalHipExerciseInfo:
            finalHipExerciseInfoView
        case .hipCircleExercise:
            hipCircleExerciseView
        case .packageOptions:
            packageOptionsView
        }
    }

    private var introAndSideStretchView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                OberkoerperExerciseLightBeam(
                    color: blue,
                    rotation: introLightRotation(for: t),
                    opacity: introLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                 .frame(height: 10)

                    Text(sideStretchTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                   

                    ZStack {
                        if let bubble = introBubbleText(for: t) {
                            OberkoerperSpeechBubble(text: bubble)
                                .offset(x: -8, y: -180)
                        }

                        if t < sideStretchCountdownDuration {
                            BodyIntroCharacterScene(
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
                            SideStretchExerciseFigure(
                                elapsed: t,
                                color: blue,
                                countdownDuration: sideStretchCountdownDuration,
                                holdDuration: sideStretchHoldDuration,
                                switchPause: sideStretchSwitchPause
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

                    if let secs = sideStretchRemainingCounter(for: t) {
                        Text("Noch \(secs) Sekunden")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(sideStretchCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(sideStretchBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if sideStretchShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextBackExerciseInfo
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
                                currentScreen = .introAndSideStretch
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .nextBackExerciseInfo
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

    private var nextBackExerciseInfoView: some View {
        ZStack {
            bg.ignoresSafeArea()

            OberkoerperExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Nächste Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Rücken sanft runden")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .multilineTextAlignment(.center)

                OberkoerperSpeechBubble(text: "Das hast du richtig gut gemacht.\nJetzt entspannen wir\ndeinen Rücken.")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .introAndSideStretch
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
                            currentScreen = .backStretchExercise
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

    private var backStretchExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                OberkoerperExerciseLightBeam(
                    color: blue,
                    rotation: backStretchLightRotation(for: t),
                    opacity: backStretchLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 10)

                    Text(backStretchTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if backStretchShowCompletionBubble(for: t) {
                            OberkoerperSpeechBubble(text: "Perfekt.\nJetzt kommt noch die letzte Übung.\nWollen wir starten?")
                                .offset(x: -8, y: -180)
                        }

                        BackStretchExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: backStretchCountdownDuration,
                            firstHoldDuration: backStretchHoldDuration,
                            releasePause: backStretchReleasePause,
                            secondHoldDuration: backStretchSecondHoldDuration
                        )
                        .frame(width: 320, height: 390)

                        if t < backStretchCountdownDuration {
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

                    if let secs = backStretchRemainingCounter(for: t) {
                        Text("Noch \(secs) Sekunden")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(backStretchCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(backStretchBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if backStretchShowCompletionBubble(for: t) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalHipExerciseInfo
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
                                currentScreen = .nextBackExerciseInfo
                            },
                            restartAction: {
                                resetTiming()
                            },
                            skipAction: {
                                isPaused = false
                                pauseDate = nil
                                currentScreen = .finalHipExerciseInfo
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

    private var finalHipExerciseInfoView: some View {
        ZStack {
            bg.ignoresSafeArea()

            OberkoerperExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Letzte Übung")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Hüfte kreisen")
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))

                OberkoerperSpeechBubble(text: "Perfekt.\nJetzt kommt noch die letzte Übung.\nWollen wir starten?")
                    .padding(.horizontal, 24)

                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            resetTiming()
                            currentScreen = .backStretchExercise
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
                            currentScreen = .hipCircleExercise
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
            .padding(.horizontal, 44)
        }
    }

    private var hipCircleExerciseView: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = adjustedElapsed(at: context.date)

            ZStack {
                bg.ignoresSafeArea()

                OberkoerperExerciseLightBeam(
                    color: blue,
                    rotation: hipCircleLightRotation(for: t),
                    opacity: hipCircleLightOpacity(for: t)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topControlBar(currentDate: context.date)

                    Spacer().frame(height: 10)

                    Text(hipCircleTopStatus(for: t))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(height: 40)

                    Spacer()

                    ZStack {
                        if hipCircleShowCompletionBubble(for: t) {
                            OberkoerperSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                                .offset(x: -8, y: -180)
                        }

                        HipCircleExerciseFigure(
                            elapsed: t,
                            color: blue,
                            countdownDuration: hipCircleCountdownDuration,
                            forwardRounds: hipCircleForwardRounds,
                            backwardRounds: hipCircleBackwardRounds,
                            secondsPerCircle: hipCircleSecondsPerCircle,
                            pauseBetweenDirections: hipCirclePauseBetweenDirections
                        )
                        .frame(width: 320, height: 390)

                        if t < hipCircleCountdownDuration {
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

                    if let reps = hipCircleRepetitionCounter(for: t) {
                        Text("Noch \(reps) Wiederholungen")
                            .font(.headline)
                            .foregroundStyle(Color.white.opacity(0.82))
                            .scaleEffect(hipCircleCounterPulse(for: t))
                            .frame(height: 30)
                    } else {
                        Spacer().frame(height: 30)
                    }

                    Text(hipCircleBottomText(for: t))
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(height: 34)

                    if hipCircleShowCompletionBubble(for: t) {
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
                                currentScreen = .finalHipExerciseInfo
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

            OberkoerperExerciseLightBeam(color: blue, rotation: -18, opacity: 0.10)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Text("Paket abgeschlossen")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                OberkoerperSpeechBubble(text: "Das hast du wirklich toll gemacht.\nDu kannst stolz auf dich sein.")
                    .padding(.horizontal, 24)

                VStack(spacing: 14) {
                    Button {
                        resetTiming()
                        currentScreen = .introAndSideStretch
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
                        currentScreen = .introAndSideStretch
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
        GeometryReader { geo in
            let safeBottom = geo.safeAreaInsets.bottom

            ZStack {
                // Center: "Neu" höher setzen
                VStack {
                    Spacer()
                    Button(action: restartAction) {
                        Text("Neu")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 150, height: 44)
                            .background(
                                Capsule()
                                    .fill(blue.opacity(0.85))
                            )
                    }
                    .padding(.bottom, safeBottom + 26) // höher als vorher (war 50 fix)
                }

                // Links: Zurück mit mehr Luft und etwas mehr Icon/Text-Abstand
                VStack {
                    Spacer()
                    HStack {
                        Button(action: backAction) {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.left")
                                Text("Zurück")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.72))
                            .contentShape(Rectangle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 26)
                    .padding(.bottom, safeBottom + 10)
                }

                // Rechts: Überspringen mit mehr Luft und etwas mehr Icon/Text-Abstand
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: skipAction) {
                            HStack(spacing: 8) {
                                Text("Überspringen")
                                Image(systemName: "arrow.right")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.72))
                            .contentShape(Rectangle())
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.bottom, safeBottom + 10)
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
        currentScreen = .introAndSideStretch
    }

    private func resetTiming() {
        sceneStart = Date()
        isPaused = false
        pauseDate = nil
        totalPausedTime = 0
    }

   

    private func introBubbleText(for t: Double) -> String? {
        if t >= firstBubbleStart && t < firstBubbleEnd {
            return "Schön, dass du da bist.\nJetzt ist dein Oberkörper dran.\nLass uns das ruhig angehen."
        }

        if t >= secondBubbleStart && t < secondBubbleEnd {
            return "Manchmal hilft es,\nden Oberkörper sanft zu bewegen,\num wieder lockerer zu werden."
        }

        if sideStretchShowCompletionBubble(for: t) {
            return "Das hast du richtig gut gemacht.\nDeine Seiten fühlen sich\njetzt schon freier an."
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

    private func introLightRotation(for t: Double) -> Double {
        if t < enterStart { return -18 }
        if t >= wobbleStart && t < wobbleEnd {
            let local = t - wobbleStart
            return -18 + sin(local * 2.8) * 10
        }
        return -18
    }

    private func introLightOpacity(for t: Double) -> Double {
        if t >= wobbleStart && t < wobbleEnd { return 0.18 }
        if t >= countdownStart { return 0.16 }
        return 0.10
    }

    

    private func sideStretchLeftStart() -> Double { sideStretchCountdownDuration }
    private func sideStretchLeftEnd() -> Double { sideStretchLeftStart() + sideStretchHoldDuration }
    private func sideStretchMiddleEnd() -> Double { sideStretchLeftEnd() + sideStretchSwitchPause }
    private func sideStretchRightEnd() -> Double { sideStretchMiddleEnd() + sideStretchHoldDuration }
    private func sideStretchFinalEnd() -> Double { sideStretchRightEnd() + sideStretchSwitchPause }

    private func sideStretchShowCompletionBubble(for t: Double) -> Bool {
        t >= sideStretchFinalEnd()
    }

    private func sideStretchTopStatus(for t: Double) -> String {
        if t < sideStretchCountdownDuration { return "" }
        return sideStretchShowCompletionBubble(for: t) ? "Fertig" : "Seitlich dehnen"
    }

    private func sideStretchBottomText(for t: Double) -> String {
        if t >= countdownStart && t < countdownEnd {
            return "Bewegungsübung startet"
        }
        if t >= sideStretchLeftStart() && t < sideStretchLeftEnd() {
            return "10 Sekunden links halten"
        }
        if t >= sideStretchLeftEnd() && t < sideStretchMiddleEnd() {
            return "Seite wechseln"
        }
        if t >= sideStretchMiddleEnd() && t < sideStretchRightEnd() {
            return "10 Sekunden rechts halten"
        }
        if t >= sideStretchRightEnd() && t < sideStretchFinalEnd() {
            return "Kurz lösen"
        }
        if t >= sideStretchFinalEnd() {
            return "Gut gemacht"
        }
        return ""
    }

    private func sideStretchRemainingCounter(for t: Double) -> Int? {
        if t >= sideStretchLeftStart() && t < sideStretchLeftEnd() {
            return max(1, Int(ceil(sideStretchLeftEnd() - t)))
        }
        if t >= sideStretchMiddleEnd() && t < sideStretchRightEnd() {
            return max(1, Int(ceil(sideStretchRightEnd() - t)))
        }
        return nil
    }

    private func sideStretchCounterPulse(for t: Double) -> CGFloat {
        func pulse(end: Double, current: Double) -> CGFloat {
            let frac = (end - current).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= sideStretchLeftStart() && t < sideStretchLeftEnd() {
            return pulse(end: sideStretchLeftEnd(), current: t)
        }
        if t >= sideStretchMiddleEnd() && t < sideStretchRightEnd() {
            return pulse(end: sideStretchRightEnd(), current: t)
        }
        return 1.0
    }

 

    private func backStretchFirstStart() -> Double { backStretchCountdownDuration }
    private func backStretchFirstEnd() -> Double { backStretchFirstStart() + backStretchHoldDuration }
    private func backStretchReleaseEnd() -> Double { backStretchFirstEnd() + backStretchReleasePause }
    private func backStretchSecondEnd() -> Double { backStretchReleaseEnd() + backStretchSecondHoldDuration }

    private func backStretchShowCompletionBubble(for t: Double) -> Bool {
        t >= backStretchSecondEnd()
    }

    private func backStretchTopStatus(for t: Double) -> String {
        if t < backStretchCountdownDuration { return "Rücken sanft runden" }
        return backStretchShowCompletionBubble(for: t) ? "Fertig" : "Rücken sanft runden"
    }

    private func backStretchBottomText(for t: Double) -> String {
        if t < backStretchCountdownDuration {
            return "Bewegungsübung startet"
        }
        if t >= backStretchFirstStart() && t < backStretchFirstEnd() {
            return "12 Sekunden halten"
        }
        if t >= backStretchFirstEnd() && t < backStretchReleaseEnd() {
            return "Kurz lösen"
        }
        if t >= backStretchReleaseEnd() && t < backStretchSecondEnd() {
            return "12 Sekunden halten"
        }
        if t >= backStretchSecondEnd() {
            return "Gut gemacht"
        }
        return ""
    }

    private func backStretchRemainingCounter(for t: Double) -> Int? {
        if t >= backStretchFirstStart() && t < backStretchFirstEnd() {
            return max(1, Int(ceil(backStretchFirstEnd() - t)))
        }
        if t >= backStretchReleaseEnd() && t < backStretchSecondEnd() {
            return max(1, Int(ceil(backStretchSecondEnd() - t)))
        }
        return nil
    }

    private func backStretchCounterPulse(for t: Double) -> CGFloat {
        func pulse(end: Double, current: Double) -> CGFloat {
            let frac = (end - current).truncatingRemainder(dividingBy: 1.0)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= backStretchFirstStart() && t < backStretchFirstEnd() {
            return pulse(end: backStretchFirstEnd(), current: t)
        }
        if t >= backStretchReleaseEnd() && t < backStretchSecondEnd() {
            return pulse(end: backStretchSecondEnd(), current: t)
        }
        return 1.0
    }

    private func backStretchLightRotation(for t: Double) -> Double {
        if t < backStretchCountdownDuration { return -18 }
        if t >= backStretchFirstStart() && t < backStretchFirstEnd() { return -26 }
        if t >= backStretchFirstEnd() && t < backStretchReleaseEnd() { return -18 }
        if t >= backStretchReleaseEnd() && t < backStretchSecondEnd() { return -26 }
        return -18
    }

    private func backStretchLightOpacity(for t: Double) -> Double {
        if t < backStretchCountdownDuration { return 0.10 }
        if t >= backStretchFirstStart() && t < backStretchFirstEnd() { return 0.22 }
        if t >= backStretchReleaseEnd() && t < backStretchSecondEnd() { return 0.22 }
        return 0.10
    }

    

    private func hipCircleForwardTotal() -> Double {
        Double(hipCircleForwardRounds) * hipCircleSecondsPerCircle
    }

    private func hipCircleBackwardStart() -> Double {
        hipCircleCountdownDuration + hipCircleForwardTotal() + hipCirclePauseBetweenDirections
    }

    private func hipCircleBackwardTotal() -> Double {
        Double(hipCircleBackwardRounds) * hipCircleSecondsPerCircle
    }

    private func hipCircleExerciseEnd() -> Double {
        hipCircleBackwardStart() + hipCircleBackwardTotal()
    }

    private func hipCircleShowCompletionBubble(for t: Double) -> Bool {
        t >= hipCircleExerciseEnd()
    }

    private func hipCircleTopStatus(for t: Double) -> String {
        if t < hipCircleCountdownDuration { return "Hüfte kreisen" }
        return hipCircleShowCompletionBubble(for: t) ? "Fertig" : "Hüfte kreisen"
    }

    private func hipCircleBottomText(for t: Double) -> String {
        let forwardEnd = hipCircleCountdownDuration + hipCircleForwardTotal()
        let backwardStart = hipCircleBackwardStart()
        let end = hipCircleExerciseEnd()

        if t < hipCircleCountdownDuration {
            return "Bewegungsübung startet"
        }
        if t >= hipCircleCountdownDuration && t < forwardEnd {
            return "\(hipCircleForwardRounds)x im Uhrzeigersinn"
        }
        if t >= forwardEnd && t < backwardStart {
            return "Kurze Pause"
        }
        if t >= backwardStart && t < end {
            return "\(hipCircleBackwardRounds)x gegen den Uhrzeigersinn"
        }
        if t >= end {
            return "Gut gemacht"
        }
        return ""
    }

    private func hipCircleRepetitionCounter(for t: Double) -> Int? {
        let forwardEnd = hipCircleCountdownDuration + hipCircleForwardTotal()
        let backwardStart = hipCircleBackwardStart()
        let backwardEnd = hipCircleExerciseEnd()

        if t >= hipCircleCountdownDuration && t < forwardEnd {
            let local = t - hipCircleCountdownDuration
            let completed = Int(floor(local / hipCircleSecondsPerCircle))
            return max(hipCircleForwardRounds - completed, 1)
        }

        if t >= backwardStart && t < backwardEnd {
            let local = t - backwardStart
            let completed = Int(floor(local / hipCircleSecondsPerCircle))
            return max(hipCircleBackwardRounds - completed, 1)
        }

        return nil
    }

    private func hipCircleCounterPulse(for t: Double) -> CGFloat {
        let forwardEnd = hipCircleCountdownDuration + hipCircleForwardTotal()
        let backwardStart = hipCircleBackwardStart()
        let backwardEnd = hipCircleExerciseEnd()

        func pulse(local: Double) -> CGFloat {
            let frac = local.truncatingRemainder(dividingBy: hipCircleSecondsPerCircle)
            let active = max(0, 1 - min(frac / 0.35, 1))
            return 1 + CGFloat(active * 0.12)
        }

        if t >= hipCircleCountdownDuration && t < forwardEnd {
            return pulse(local: t - hipCircleCountdownDuration)
        }
        if t >= backwardStart && t < backwardEnd {
            return pulse(local: t - backwardStart)
        }
        return 1.0
    }

    private func hipCircleLightRotation(for t: Double) -> Double {
        let forwardEnd = hipCircleCountdownDuration + hipCircleForwardTotal()
        let backwardStart = hipCircleBackwardStart()
        let backwardEnd = hipCircleExerciseEnd()

        if t < hipCircleCountdownDuration { return -18 }
        if t >= hipCircleCountdownDuration && t < forwardEnd {
            let local = t - hipCircleCountdownDuration
            return -18 - (local / hipCircleSecondsPerCircle) * 150
        }
        if t >= forwardEnd && t < backwardStart { return -18 }
        if t >= backwardStart && t < backwardEnd {
            let local = t - backwardStart
            return -18 + (local / hipCircleSecondsPerCircle) * 150
        }
        return -18
    }

    private func hipCircleLightOpacity(for t: Double) -> Double {
        let forwardEnd = hipCircleCountdownDuration + hipCircleForwardTotal()
        let backwardStart = hipCircleBackwardStart()
        let backwardEnd = hipCircleExerciseEnd()

        if t < hipCircleCountdownDuration { return 0.10 }
        if t >= hipCircleCountdownDuration && t < forwardEnd { return 0.22 }
        if t >= forwardEnd && t < backwardStart { return 0.08 }
        if t >= backwardStart && t < backwardEnd { return 0.22 }
        return 0.10
    }
}

enum BodyScreenState {
    case introAndSideStretch
    case nextBackExerciseInfo
    case backStretchExercise
    case finalHipExerciseInfo
    case hipCircleExercise
    case packageOptions
}

struct OberkoerperPeekHeadView: View {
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

struct BodyIntroCharacterScene: View {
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
                OberkoerperPeekHeadView(
                    color: color,
                    peekProgress: progress(elapsed, start: peekStart, end: peekEnd),
                    retreatProgress: 0
                )
            } else {
                BodyIntroFigure(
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

struct BodyIntroFigure: View {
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
        let bodyRotation = wobble * 5
        let armBalance = armBalanceAmount(elapsed: elapsed)

        let headCenterX: CGFloat = 160 + CGFloat(wobble) * 8
        let headCenterY: CGFloat = 88
        let bodyTopX: CGFloat = 160
        let bodyTopY: CGFloat = 124
        let bodyBottomX: CGFloat = 160
        let bodyBottomY: CGFloat = 220
        let neckTopX: CGFloat = 160 + CGFloat(wobble) * 6
        let neckTopY: CGFloat = 116

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: bodyTopX, y: bodyTopY))
                path.addLine(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 116 - armBalance * 10 + swing * 8, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 160, y: 150))
                path.addLine(to: CGPoint(x: 204 + armBalance * 10 - swing * 8, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
                path.addLine(to: CGPoint(x: 126 - swing * 16, y: 300 + abs(swing) * 4))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: bodyBottomX, y: bodyBottomY))
                path.addLine(to: CGPoint(x: 194 + swing * 16, y: 300 + abs(swing) * 4))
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
        return sin(local * .pi * 2.5) * (1 - local * 0.2)
    }

    private func armBalanceAmount(elapsed: Double) -> Double {
        if elapsed < wobbleStart || elapsed > wobbleEnd { return 0 }
        let local = elapsed - wobbleStart
        return sin(local * 5.2)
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

struct SideStretchExerciseFigure: View {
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

        let isLeftStretch = elapsed >= leftStart && elapsed < leftEnd
        let isRightStretch = elapsed >= middleEnd && elapsed < rightEnd

        let bodyTop = CGPoint(x: 160, y: 124)
        let shoulderPoint = CGPoint(x: 160, y: 150)

        let headCenter: CGPoint
        let bodyBottom: CGPoint
        let leftLegEnd: CGPoint
        let rightLegEnd: CGPoint

        if isLeftStretch {
            headCenter = CGPoint(x: 144, y: 94)
            bodyBottom = CGPoint(x: 172, y: 220)
            leftLegEnd = CGPoint(x: 128, y: 300)
            rightLegEnd = CGPoint(x: 196, y: 300)
        } else if isRightStretch {
            headCenter = CGPoint(x: 176, y: 94)
            bodyBottom = CGPoint(x: 148, y: 220)
            leftLegEnd = CGPoint(x: 124, y: 300)
            rightLegEnd = CGPoint(x: 192, y: 300)
        } else {
            headCenter = CGPoint(x: 160, y: 88)
            bodyBottom = CGPoint(x: 160, y: 220)
            leftLegEnd = CGPoint(x: 126, y: 300)
            rightLegEnd = CGPoint(x: 194, y: 300)
        }

        return ZStack {
            if isLeftStretch {
                Path { path in
                    path.move(to: bodyTop)
                    path.addQuadCurve(
                        to: bodyBottom,
                        control: CGPoint(x: 188, y: 182)
                    )
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
            } else if isRightStretch {
                Path { path in
                    path.move(to: bodyTop)
                    path.addQuadCurve(
                        to: bodyBottom,
                        control: CGPoint(x: 132, y: 182)
                    )
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
            } else {
                Path { path in
                    path.move(to: bodyTop)
                    path.addLine(to: bodyBottom)
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
            }

            if isLeftStretch {
                Path { path in
                    path.move(to: CGPoint(x: 152, y: 120))
                    path.addQuadCurve(
                        to: CGPoint(x: 96, y: 64),
                        control: CGPoint(x: 126, y: 86)
                    )
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

                Path { path in
                    path.move(to: shoulderPoint)
                    path.addLine(to: CGPoint(x: 196, y: 224))
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
            } else if isRightStretch {
                Path { path in
                    path.move(to: CGPoint(x: 168, y: 120))
                    path.addQuadCurve(
                        to: CGPoint(x: 224, y: 64),
                        control: CGPoint(x: 194, y: 86)
                    )
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

                Path { path in
                    path.move(to: shoulderPoint)
                    path.addLine(to: CGPoint(x: 124, y: 224))
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
            } else {
                Path { path in
                    path.move(to: shoulderPoint)
                    path.addLine(to: CGPoint(x: 116, y: 176))
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

                Path { path in
                    path.move(to: shoulderPoint)
                    path.addLine(to: CGPoint(x: 204, y: 176))
                }
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
            }

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: leftLegEnd)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: bodyBottom)
                path.addLine(to: rightLegEnd)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(headCenter)
        }
    }
}

struct BackStretchExerciseFigure: View {
    let elapsed: Double
    let color: Color
    let countdownDuration: Double
    let firstHoldDuration: Double
    let releasePause: Double
    let secondHoldDuration: Double

    var body: some View {
        let firstStart = countdownDuration
        let firstEnd = firstStart + firstHoldDuration
        let releaseEnd = firstEnd + releasePause
        let secondEnd = releaseEnd + secondHoldDuration

        let rounded = (elapsed >= firstStart && elapsed < firstEnd) || (elapsed >= releaseEnd && elapsed < secondEnd)

        let headX: CGFloat = rounded ? 150 : 160
        let headY: CGFloat = rounded ? 104 : 88
        let chestX: CGFloat = rounded ? 148 : 160
        let chestY: CGFloat = rounded ? 136 : 124
        let hipX: CGFloat = 160
        let hipY: CGFloat = 220

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: chestX, y: chestY))
                path.addQuadCurve(
                    to: CGPoint(x: hipX, y: hipY),
                    control: CGPoint(x: rounded ? 132 : 160, y: 178)
                )
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: chestX, y: 154))
                path.addLine(to: CGPoint(x: rounded ? 126 : 116, y: rounded ? 170 : 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: chestX, y: 154))
                path.addLine(to: CGPoint(x: rounded ? 174 : 204, y: rounded ? 170 : 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: hipX, y: hipY))
                path.addLine(to: CGPoint(x: 126, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: hipX, y: hipY))
                path.addLine(to: CGPoint(x: 194, y: 300))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(x: headX, y: headY)
        }
    }
}

struct HipCircleExerciseFigure: View {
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

        let orbit = hipOffset(
            elapsed: elapsed,
            countdownDuration: countdownDuration,
            forwardTotal: forwardTotal,
            backwardStart: backwardStart,
            backwardTotal: backwardTotal
        )

        let headCenter = CGPoint(x: 160, y: 88)
        let shoulderCenter = CGPoint(x: 160, y: 148)
        let hipCenter = CGPoint(x: 160 + orbit.width, y: 220 + orbit.height)

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 160, y: 124))
                path.addLine(to: hipCenter)
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: shoulderCenter)
                path.addLine(to: CGPoint(x: 116 + orbit.width * 0.15, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: shoulderCenter)
                path.addLine(to: CGPoint(x: 204 + orbit.width * 0.15, y: 176))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: hipCenter)
                path.addLine(to: CGPoint(x: 126 + orbit.width * 0.6, y: 300 + orbit.height * 0.2))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Path { path in
                path.move(to: hipCenter)
                path.addLine(to: CGPoint(x: 194 + orbit.width * 0.6, y: 300 + orbit.height * 0.2))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            Circle()
                .stroke(color, lineWidth: 8)
                .frame(width: 58, height: 58)
                .position(headCenter)
        }
    }

    private func hipOffset(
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
            return CGSize(width: cos(angle) * 18, height: sin(angle) * 10)
        }

        if elapsed < backwardStart { return .zero }

        if elapsed < backwardStart + backwardTotal {
            let local = elapsed - backwardStart
            let angle = (local / secondsPerCircle) * (.pi * 2)
            return CGSize(width: cos(angle) * 18, height: sin(angle) * 10)
        }

        return .zero
    }
}

struct OberkoerperSpeechBubble: View {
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

            OberkoerperBubbleTail()
                .fill(Color.white)
                .frame(width: 28, height: 16)
                .offset(x: 28, y: -2)
        }
    }
}

struct OberkoerperBubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

struct OberkoerperExerciseLightBeam: View {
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
    OberkoerperPaketView(onNext: {})
}

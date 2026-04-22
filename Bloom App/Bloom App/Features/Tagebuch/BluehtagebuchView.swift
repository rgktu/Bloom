import SwiftUI

struct DiaryView: View {
    
    @EnvironmentObject var manager: DiaryManager // Damit greifst du auf den globalen Manager zu
    @Environment(\.dismiss) var dismiss
    @State private var animateGradient = false
    @State private var currentStep = 1
    @State private var selectedPrompt: String = ""
    @State private var promptAnswer: String = ""
    @State private var freeJournalText: String = ""
    @State private var randomPrompts: [String] = []
    
    
    
    
    let allQuestions = [
            // Fokus: Dankbarkeit & Positives
            "Wofür bist du heute besonders dankbar?",
            "Was war der schönste Moment deines Tages?",
            "Was hat dich heute zum Lächeln gebracht?",
            
            // Fokus: Self-Care & Achtsamkeit
            "Was hast du heute nur für dich selbst getan?",
            "Wie hast du heute für deinen Körper gesorgt?",
            "Welche Begegnung oder welches Gespräch tat dir heute gut?",
            
            // Fokus: Reflexion & Wachstum
            "Worauf bist du heute stolz (auch wenn es eine Kleinigkeit ist)?",
            "Was hat dir heute Energie gegeben?",
            "Gibt es etwas, das du heute gerne loslassen möchtest?",
            "Welcher Gedanke hat dich heute am meisten begleitet?",
            
            // Fokus: Kreativ / Abschluss
            "Wenn der heutige Tag ein Buchkapitel wäre, wie hieße es?",
            "Was nimmst du als Erkenntnis aus dem heutigen Tag mit?"
        ]

    var body: some View {
        ZStack {
            // DEIN ORIGINALES DESIGN (Farben & Animation)
            ZStack {
                Color(red: 0.03, green: 0.05, blue: 0.12)
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 450, height: 450)
                    .blur(radius: 80)
                    .offset(x: animateGradient ? 100 : -100, y: animateGradient ? -150 : 150)
                
                Circle()
                    .fill(Color.purple.opacity(0.15))
                    .frame(width: 400, height: 400)
                    .blur(radius: 80)
                    .offset(x: animateGradient ? -120 : 120, y: animateGradient ? 100 : -100)
            }
            .ignoresSafeArea()
            .onAppear {
                refreshPrompts()
                withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                    animateGradient.toggle()
                }
            }

            VStack(spacing: 0) {
                // HEADER (Jetzt mit mehr Platz zum Rand)
                headerView
                    .padding(.horizontal, 25)
                    .padding(.top, 10)
                    .padding(.bottom, 10)
                
                VStack {
                    if currentStep == 1 {
                        VStack(alignment: .leading, spacing: 25) {
                            Text("Wähle einen Fokus")
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.top, 20)
                            
                            VStack(spacing: 14) {
                                ForEach(randomPrompts, id: \.self) { prompt in
                                    Button(action: {
                                        selectedPrompt = prompt
                                        withAnimation(.spring()) { currentStep = 2 }
                                    }) {
                                        Text(prompt)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(20)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            // Runder & ohne ekligen Rahmen
                                            .background(RoundedRectangle(cornerRadius: 25, style: .continuous).fill(Color.white.opacity(0.07)))
                                    }
                                }
                                
                                HStack(spacing: 20) {
                                    // DEIN ORIGINALER ZUFALLS-BUTTON
                                    Button(action: {
                                        withAnimation(.easeInOut) { refreshPrompts() }
                                    }) {
                                        HStack {
                                            Image(systemName: "arrow.clockwise")
                                            Text("Neu laden")
                                        }
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.5))
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 15)
                                        .background(Capsule().fill(Color.white.opacity(0.1)))
                                    }
                                    
                                    Button(action: {
                                        selectedPrompt = "Freies Schreiben"
                                        withAnimation(.spring()) { currentStep = 3 }
                                    }) {
                                        Text("Frei schreiben")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.blue)
                                    }
                                }
                                .padding(.top, 10)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 25)
                        
                    } else if currentStep == 2 {
                        editorScreen(title: selectedPrompt, text: $promptAnswer) {
                            withAnimation(.spring()) { currentStep = 3 }
                        }
                    } else if currentStep == 3 {
                        editorScreen(title: "Freie Seite", text: $freeJournalText) {
                            withAnimation(.spring()) { currentStep = 4 }
                        }
                    } else {
                        completionView
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }

    private func refreshPrompts() {
        randomPrompts = Array(allQuestions.shuffled().prefix(3))
    }

    // EDITOR SCREEN (Jetzt optimiert zum Schreiben)
    private func editorScreen(title: String, text: Binding<String>, onNext: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.title3.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 25)
            
            // TextEditor ohne hässlichen Rahmen, weiche Ecken
            TextEditor(text: text)
                .scrollContentBackground(.hidden)
                .padding(20)
                .background(RoundedRectangle(cornerRadius: 30, style: .continuous).fill(Color.white.opacity(0.06)))
                .foregroundColor(.white)
                .font(.system(size: 18))
                .padding(.horizontal, 20)
            
            Spacer()
            
            Button(action: onNext) {
                HStack {
                    Text("Weiter")
                    Image(systemName: "arrow.right")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Capsule().fill(Color.blue))
            }
            .padding(.horizontal, 25)
            .padding(.bottom, 30)
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: {
                if currentStep > 1 && currentStep < 4 {
                    withAnimation { currentStep -= 1 }
                } else {
                    dismiss()
                }
            }) {
                Image(systemName: currentStep > 1 && currentStep < 4 ? "chevron.left" : "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(12)
                    .background(Circle().fill(.white.opacity(0.1)))
            }
            Spacer()
            Text("Blühungstagebuch").font(.headline).foregroundColor(.white)
            Spacer()
            Text("\(min(currentStep, 3))/3")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 50)
        }
    }

    private var completionView: some View {
        VStack(spacing: 30) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 80))
                .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
            
            Text("Gespeichert")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            Button("Fertig") {
                            // Hier werden die Daten jetzt SAUBER getrennt an den Manager übergeben!
                            manager.addBluehEntry(
                                mood: 5.0, // Falls du später einen Stimmungsslider hast, kannst du den hier einbauen
                                promptQuestion: selectedPrompt,
                                promptAnswer: promptAnswer,
                                freeText: freeJournalText
                            )
                            dismiss()
                        }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Capsule().fill(Color.blue))
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
        }
    }
}

#Preview {
    DiaryView()
        .environmentObject(DiaryManager())
}

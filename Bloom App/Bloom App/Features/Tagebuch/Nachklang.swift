import SwiftUI

struct DiaryEntryView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var manager: DiaryManager
    
    @State private var currentStep = 1
    @State private var animateGradient = false
    @State private var contentOpacity: Double = 0
    
    @State private var time = Date()
    @State private var location = ""
    @State private var locationCustom = ""
    @State private var company = ""
    @State private var activity = ""
    @State private var activityCustom = ""
    @State private var stressLevel: Double = 5
    @State private var firstNotice = ""
    @State private var symptoms: Set<String> = []
    @State private var symptomCustom = ""
    @State private var thought = ""
    @State private var peakIntensity: Double = 5
    @State private var reaction = ""
    @State private var reactionCustom = ""
    @State private var duration = ""
    @State private var realityCheck = ""

    var body: some View {
        ZStack {
            ZStack {
                Color(red: 0.03, green: 0.05, blue: 0.12)
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 400, height: 400)
                    .blur(radius: 80)
                    .offset(x: animateGradient ? 100 : -100, y: animateGradient ? -150 : 150)
                
                Circle()
                    .fill(Color.purple.opacity(0.15))
                    .frame(width: 350, height: 350)
                    .blur(radius: 80)
                    .offset(x: animateGradient ? -120 : 120, y: animateGradient ? 100 : -100)
            }
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                    animateGradient.toggle()
                }
            }
            
            VStack(spacing: 0) {
                headerView
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                
                ZStack {
                    VStack {
                        Spacer()
                        switch currentStep {
                        case 1:
                            // FIX: colorInvert + colorMultiply entfernt → Uhrzeit ist jetzt weiß erkennbar
                            StepContent(title: "Um wie viel Uhr fing es ungefähr an?", onCancel: { dismiss() }) {
                                HStack(spacing: 10) {
                                    DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                                        .datePickerStyle(.wheel)
                                        .labelsHidden()
                                        .colorScheme(.dark)
                                        .frame(width: 200)
                                    Text("Uhr")
                                        .font(.title3.bold())
                                        .foregroundColor(.white)
                                }
                            } onNext: { nextStep() }
                            
                        case 2:
                            // FIX: "Unterwegs" aus Ortsoptionen entfernt (ergibt keinen Sinn als Ort)
                            StepContent(title: "Wo warst du?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["Zuhause", "Arbeit/Schule", "Supermarkt", "Draußen", "Öffentliche Verkehrsmittel", "Anderer Ort"], selection: $location, showTextField: $locationCustom, customTag: "Anderer Ort")
                            } onNext: { nextStep() }
                            
                        case 3: StepContent(title: "Mit wem warst du?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["Allein", "Vertraute Person", "Mehrere Vertraute", "Unbekannte", "Menschenmenge"], selection: $company)
                            } onNext: { nextStep() }
                            
                        case 4:
                            // FIX: "Unterwegs sein" durch "Pendeln/Fahren" ersetzt – passt besser zu "Was hast du gemacht?"
                            StepContent(title: "Was hast du gerade gemacht?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["Ruhige Tätigkeit", "Pendeln/Fahren", "Sport", "Warten", "Vortrag/Präsentation", "Etwas anderes"], selection: $activity, showTextField: $activityCustom, customTag: "Etwas anderes")
                            } onNext: { nextStep() }
                            
                        case 5: StepContent(title: "Wie hoch war dein Stresslevel davor?", onCancel: { dismiss() }) {
                                DynamicSliderCircle(value: $stressLevel)
                            } onNext: { nextStep() }
                            
                        case 6: StepContent(title: "Was hast du zuerst bemerkt?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["Körpergefühl", "Gedanke/Bild", "Situation", "Geräusch/Anblick", "Weiß nicht"], selection: $firstNotice)
                            } onNext: { nextStep() }
                            
                        case 7: StepContent(title: "Welche Symptome hattest du?", onCancel: { dismiss() }) {
                                SymptomGrid(selectedSymptoms: $symptoms, customSymptom: $symptomCustom)
                            } onNext: { nextStep() }
                            
                        case 8: StepContent(title: "Dein schlimmster Gedanke?", onCancel: { dismiss() }) {
                                CustomTransparentEditor(text: $thought, placeholder: "Ich hatte Angst, dass...")
                            } onNext: { nextStep() }
                            
                        case 9: StepContent(title: "Panik-Stärke am Höhepunkt?", onCancel: { dismiss() }) {
                                DynamicSliderCircle(value: $peakIntensity)
                            } onNext: { nextStep() }
                            
                        case 10: StepContent(title: "Was hast du getan?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["Geflohen", "Hilfe gesucht", "Techniken", "Ablenkung", "Nichts", "Etwas anderes"], selection: $reaction, showTextField: $reactionCustom, customTag: "Etwas anderes")
                            } onNext: { nextStep() }
                            
                        case 11:
                            // FIX: "Ich weiß es nicht genau" als Option hinzugefügt
                            StepContent(title: "Wie lange dauerte es?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["< 5 Min", "5-15 Min", "15-30 Min", "> 30 Min", "Ich weiß es nicht genau"], selection: $duration)
                            } onNext: { nextStep() }
                            
                        case 12:
                            // FIX: Frage präziser formuliert
                            StepContent(title: "Ist eingetreten, wovor du dich gefürchtet hast?", onCancel: { dismiss() }) {
                                OptionGrid(options: ["Nein", "Ja", "Teilweise"], selection: $realityCheck)
                            } onNext: { nextStep() }
                            
                        default: enhancedCompletionView
                        }
                        Spacer()
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                .opacity(contentOpacity)
            }
        }
        .navigationBarHidden(true)
        .onAppear { withAnimation(.easeIn(duration: 0.6)) { contentOpacity = 1 } }
    }

    private func saveAndDismiss() {
        let entry = DiaryEntry(
            date: time,
            location: location,
            locationCustom: locationCustom,
            company: company,
            activity: activity,
            activityCustom: activityCustom,
            stressLevel: stressLevel,
            firstNotice: firstNotice,
            symptoms: Array(symptoms),
            symptomCustom: symptomCustom,
            thought: thought,
            peakIntensity: peakIntensity,
            reaction: reaction,
            reactionCustom: reactionCustom,
            duration: duration,
            realityCheck: realityCheck
        )

        manager.addEntry(entry)
        dismiss()
    }
    
    private func nextStep() { withAnimation(.spring()) { currentStep += 1 } }
    private func previousStep() { withAnimation(.spring()) { currentStep -= 1 } }
    
    private var headerView: some View {
        VStack(spacing: 18) {
            HStack {
                if currentStep > 1 {
                    Button(action: { previousStep() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(12)
                            .background(Circle().fill(.white.opacity(0.1)))
                    }
                } else {
                    Spacer().frame(width: 40)
                }
                
                Spacer()
                
                Text("Nachklang").font(.headline).foregroundColor(.white)
                
                Spacer()
                
                Spacer().frame(width: 40)
            }
            HStack(spacing: 4) {
                ForEach(1...12, id: \.self) { index in
                    Capsule().fill(index <= currentStep ? Color.blue : Color.white.opacity(0.1)).frame(height: 4).frame(maxWidth: .infinity)
                }
            }
        }
    }
    
    private var enhancedCompletionView: some View {
        VStack(spacing: 40) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 100))
                .foregroundStyle(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: .blue.opacity(0.5), radius: 20)
            
            VStack(spacing: 12) {
                Text("Wunderbar!")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Deine Auswahl wurde gespeichert.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Button("Fertig") { saveAndDismiss() }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Capsule().fill(Color.blue))
                .padding(.horizontal, 40)
        }
    }
}

struct CancelButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text("Abbrechen")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Capsule().stroke(Color.white.opacity(0.3), lineWidth: 1))
        }
    }
}

struct StepContent<Content: View>: View {
    let title: String
    let content: Content
    let onNext: () -> Void
    let onCancel: () -> Void
    
    init(title: String, onCancel: @escaping () -> Void, @ViewBuilder content: () -> Content, onNext: @escaping () -> Void) {
        self.title = title
        self.onCancel = onCancel
        self.content = content()
        self.onNext = onNext
    }
    
    var body: some View {
        VStack(spacing: 40) {
            Text(title).font(.title2.bold()).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal)
            content
            VStack(spacing: 15) {
                Button(action: onNext) {
                    HStack { Text("Weiter"); Image(systemName: "arrow.right") }
                    .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 18).background(Capsule().fill(Color.blue))
                }.padding(.horizontal, 20)
                
                Button("Überspringen") {
                    onNext()
                }
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.4))
                
                CancelButton(action: onCancel)
                    .padding(.top, 60)
            }
        }
    }
}

struct DynamicSliderCircle: View {
    @Binding var value: Double
    var body: some View {
        VStack(spacing: 30) {
            ZStack {
                Circle().fill(Color.blue.opacity(0.1)).frame(width: 150 + (CGFloat(value) * 10), height: 150 + (CGFloat(value) * 10))
                    .animation(.spring(), value: value)
                Text("\(Int(value))").font(.system(size: 50 + (CGFloat(value) * 2), weight: .bold, design: .rounded)).foregroundColor(.blue)
            }
            Slider(value: $value, in: 0...10, step: 1).accentColor(.blue).padding(.horizontal, 40)
        }
    }
}

struct OptionGrid: View {
    let options: [String]
    @Binding var selection: String
    var showTextField: Binding<String>? = nil
    var customTag: String = ""
    var body: some View {
        VStack(spacing: 15) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(options, id: \.self) { option in
                    Button(action: { selection = option }) {
                        Text(option).font(.system(size: 14, weight: .medium)).foregroundColor(.white).padding(.vertical, 16).frame(maxWidth: .infinity)
                            .background(selection == option ? Color.blue : Color.white.opacity(0.05)).cornerRadius(15)
                            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                }
            }.padding(.horizontal, 20)
            if selection == customTag && showTextField != nil {
                TextField("Eingeben...", text: showTextField!).padding().background(Color.white.opacity(0.08)).cornerRadius(12).foregroundColor(.white).padding(.horizontal, 20)
            }
        }
    }
}

struct SymptomGrid: View {
    @Binding var selectedSymptoms: Set<String>
    @Binding var customSymptom: String
    let list = ["Herzrasen", "Schwindel", "Atemnot", "Zittern", "Schwitzen", "Übelkeit", "Kribbeln", "Hitze/Kälte"]
    var body: some View {
        VStack(spacing: 15) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 10) {
                ForEach(list, id: \.self) { item in
                    Button(action: {
                        if selectedSymptoms.contains(item) { selectedSymptoms.remove(item) }
                        else { selectedSymptoms.insert(item) }
                    }) {
                        Text(item).font(.caption.bold()).padding().frame(maxWidth: .infinity)
                            .background(selectedSymptoms.contains(item) ? Color.blue : Color.white.opacity(0.05))
                            .foregroundColor(.white).cornerRadius(12)
                    }
                }
            }
            HStack {
                Image(systemName: "plus.circle")
                TextField("Anderes Symptom...", text: $customSymptom)
            }.padding().background(Color.white.opacity(0.08)).cornerRadius(12).foregroundColor(.white)
        }.padding(.horizontal, 20)
    }
}

struct CustomTransparentEditor: View {
    @Binding var text: String
    let placeholder: String
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
            if text.isEmpty { Text(placeholder).foregroundColor(.white.opacity(0.3)).padding(20) }
            TextEditor(text: $text).scrollContentBackground(.hidden).foregroundColor(.white).padding(15)
        }.frame(height: 180).padding(.horizontal, 20)
    }
}

#Preview {
    DiaryEntryView()
        .environmentObject(DiaryManager())
}

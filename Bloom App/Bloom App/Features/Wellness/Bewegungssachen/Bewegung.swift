import SwiftUI

struct Bewegung: View {
    @State private var showingExercise = false
    @State private var selectedExerciseTitle = ""
    
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // MARK: - Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bewegung")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        Text("Sanfte Beruhigungsübungen")
                            .font(.subheadline)
                            .foregroundColor(.blue.opacity(0.6))
                    }
                    .padding(.horizontal)
                    .padding(.top, 30)
                    
                    // MARK: - Highlight Übung
                    VStack(spacing: 20) {
                        HStack {
                            Text("EMPFOHLEN")
                                .font(.caption2).fontWeight(.bold).foregroundColor(.white)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Color.blue.opacity(0.4)).cornerRadius(8)
                            Spacer()
                        }
                        
                        Image(systemName: "figure.stand")
                            .resizable().aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80).foregroundColor(.blue)
                        
                        Text("Erdung & Stand")
                            .font(.title2).fontWeight(.bold).foregroundColor(.white)
                        
                        Button(action: { startExercise("Erdung (Stehen)") }) {
                            Text("Starten")
                                .font(.headline).foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding()
                                .background(Color.blue).cornerRadius(15)
                        }
                    }
                    .padding(25)
                    .background(RoundedRectangle(cornerRadius: 35).fill(Color.white.opacity(0.05)))
                    .padding(.horizontal)
                    
                    // MARK: - Kategorien Liste
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Kategorien").font(.title3).fontWeight(.bold).foregroundColor(.white).padding(.horizontal)
                        
                        ExerciseRow(icon: "figure.stand", title: "Erdung (Stehen)", subtitle: "Stabilisierung & Fokus")
                            .onTapGesture { startExercise("Erdung (Stehen)") }
                        
                        ExerciseRow(icon: "figure.arms.open", title: "Schultern & Oberkörper", subtitle: "Lockerung & Atmung")
                            .onTapGesture { startExercise("Schultern & Oberkörper") }
                        
                        ExerciseRow(icon: "figure.strengthtraining.traditional", title: "Muskel-Anspannung kurz", subtitle: "Gezieltes Loslassen")
                            .onTapGesture { startExercise("Muskel-Anspannung kurz") }
                        
                        ExerciseRow(icon: "figure.mindful.movement", title: "Kurze Selbstberührung", subtitle: "Somatische Beruhigung")
                            .onTapGesture { startExercise("Kurze Selbstberührung") }
                        
                        ExerciseRow(icon: "figure.run", title: "Mini-Bewegung", subtitle: "Druckabbau & Vitalität")
                            .onTapGesture { startExercise("Mini-Bewegung") }
                    }
                }
                .padding(.bottom, 120)
            }
        }
        .fullScreenCover(isPresented: $showingExercise) {
            MovementSessionView(exerciseTitle: selectedExerciseTitle)
        }
    }
    
    private func startExercise(_ title: String) {
        selectedExerciseTitle = title
        showingExercise = true
    }
}

struct ExerciseRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 25/255, green: 35/255, blue: 65/255))
                    .frame(width: 54, height: 54)
                Image(systemName: icon).foregroundColor(.white).font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                Text(subtitle).font(.system(size: 14)).foregroundColor(.white.opacity(0.5))
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.3)).font(.system(size: 14, weight: .bold))
        }
        .padding(.vertical, 12).padding(.horizontal, 16)
        .background(Color.white.opacity(0.03)).cornerRadius(20).padding(.horizontal)
    }
}
#Preview {
    Bewegung().preferredColorScheme(.dark)
}

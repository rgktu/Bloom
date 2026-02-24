import SwiftUI

struct BluehtagebuchView: View {
    @State private var text = ""
    @Environment(\.dismiss) var dismiss // Ermöglicht das Schließen der View nach dem Speichern
    
    var body: some View {
        ZStack {
            // Hintergrund-Design passend zum Rest der App
            Color(red: 0.01, green: 0.02, blue: 0.05)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Obere Zierleiste / Header
                VStack(spacing: 8) {
                    Text("Heutige Frage".uppercased())
                        .font(.caption)
                        .bold()
                        .foregroundColor(.green)
                        .tracking(2)
                    
                    Text("Wofür bist du heute besonders dankbar?")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top, 40)
                
                // Der Texteditor
                GratitudeTransparentEditor(text: $text, placeholder: "Schreibe hier deine Gedanken...")
                
                // Speichern Button
                Button(action: {
                    saveEntry()
                }) {
                    Text("Eintrag speichern")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(
                            LinearGradient(
                                colors: [.green, Color(red: 34/255, green: 139/255, blue: 34/255)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 25)
                .disabled(text.isEmpty) // Button deaktiviert, wenn nichts geschrieben wurde
                .opacity(text.isEmpty ? 0.6 : 1.0)
                
                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Logik zum Speichern
    private func saveEntry() {
        // Hier würde später die Datenbank-Anbindung stehen
        print("Tagebucheintrag gespeichert: \(text)")
        
        // Schließt die View und kehrt zum Homescreen zurück
        dismiss()
    }
}

// MARK: - Unterstützende Komponente: GratitudeTransparentEditor
struct GratitudeTransparentEditor: View {
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Der eigentliche Editor
            TextEditor(text: $text)
                .scrollContentBackground(.hidden) // Wichtig für Transparenz auf iOS 16+
                .background(Color.white.opacity(0.05))
                .foregroundColor(.white)
                .font(.body)
                .cornerRadius(18)
                .padding(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            
            // Platzhalter-Text (verschwindet beim Tippen)
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(.white.opacity(0.2))
                    .padding(.horizontal, 15)
                    .padding(.vertical, 15)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: 250)
        .padding(.horizontal, 25)
    }
}

// MARK: - Preview (Nur für Xcode intern)
struct BluehtagebuchView_Previews: PreviewProvider {
    static var previews: some View {
        BluehtagebuchView()
    }
}


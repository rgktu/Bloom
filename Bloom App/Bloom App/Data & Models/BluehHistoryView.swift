import SwiftUI

struct BluehHistoryView: View {
    @EnvironmentObject var manager: DiaryManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Hintergrund passend zu deinem Profil
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text("Blüh-Tagebuch")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    // Unsichtbarer Button für die Symmetrie
                    Image(systemName: "chevron.left").opacity(0)
                }
                .padding()
                .background(Color.white.opacity(0.02))
                
                if manager.bluehEntries.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.1))
                        Text("Noch keine Einträge vorhanden.")
                            .foregroundColor(.white.opacity(0.4))
                        Spacer()
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Sortiert: Neueste zuerst
                            ForEach(manager.bluehEntries.sorted(by: { $0.date > $1.date })) { entry in
                                BluehEntryCard(entry: entry)
                            }
                        }
                        .padding()
                    }
                }
            }
            
            .onAppear {
                // Stellt sicher, dass die Cloud-Daten geladen werden, wenn man die Seite öffnet
                manager.fetchBluehEntriesFromFirestore()
            }
        }
        .navigationBarHidden(true)
    }
}


struct BluehEntryCard: View {
    let entry: BluehEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Datum oben links
            Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption.bold())
                .foregroundColor(.blue.opacity(0.8))
            
            // Frage und Antwort
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.promptQuestion)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white.opacity(0.6)) // Frage etwas dezenter
                
                Text(entry.promptAnswer)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
            
            // Freitext (nur anzeigen, wenn vorhanden)
            if !entry.freeText.isEmpty {
                Divider().background(Color.white.opacity(0.1))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Zusätzliche Gedanken")
                        .font(.caption.bold())
                        .foregroundColor(.purple.opacity(0.8))
                    Text(entry.freeText)
                        .font(.system(size: 15, weight: .light))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading) // Damit alle Karten gleich breit sind
        .background(Color.white.opacity(0.05))
        .cornerRadius(20)
    }
}

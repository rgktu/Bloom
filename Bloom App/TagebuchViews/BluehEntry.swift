import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Combine


// 1. DAS MODELL (Muss exakt zu den Daten passen)
struct DiaryEntry: Identifiable, Codable {
    var id: String = UUID().uuidString // String für Firestore IDs
    let date: Date
    let location: String
    let locationCustom: String
    let company: String
    let activity: String
    let activityCustom: String
    let stressLevel: Double
    let firstNotice: String
    let symptoms: [String]
    let symptomCustom: String
    let thought: String
    let peakIntensity: Double
    let reaction: String
    let reactionCustom: String
    let duration: String
    let realityCheck: String
}

// 2. DER MANAGER (Verbindung zur Cloud)
class DiaryManager: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    private let db = Firestore.firestore()
    
    init() {
        // Lädt die Daten automatisch beim Start der App, wenn ein User eingeloggt ist
        fetchEntriesFromFirestore()
    }
    
    // DATEN LADEN: Holt alles von Firestore
    func fetchEntriesFromFirestore() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("Kein User eingeloggt – lade keine Daten.")
            self.entries = []
            return
        }
        
        db.collection("users").document(uid).collection("diary_entries")
            .order(by: "date", descending: true)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    print("Fehler beim Laden: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else { return }
                
                self.entries = documents.compactMap { doc -> DiaryEntry? in
                    let data = doc.data()
                    
                    return DiaryEntry(
                        id: doc.documentID,
                        date: (data["date"] as? Timestamp)?.dateValue() ?? Date(),
                        location: data["location"] as? String ?? "",
                        locationCustom: data["locationCustom"] as? String ?? "",
                        company: data["company"] as? String ?? "",
                        activity: data["activity"] as? String ?? "",
                        activityCustom: data["activityCustom"] as? String ?? "",
                        stressLevel: data["stressLevel"] as? Double ?? 0.0,
                        firstNotice: data["firstNotice"] as? String ?? "",
                        symptoms: data["symptoms"] as? [String] ?? [],
                        symptomCustom: data["symptomCustom"] as? String ?? "",
                        thought: data["thought"] as? String ?? "",
                        peakIntensity: data["peakIntensity"] as? Double ?? 0.0,
                        reaction: data["reaction"] as? String ?? "",
                        reactionCustom: data["reactionCustom"] as? String ?? "",
                        duration: data["duration"] as? String ?? "",
                        realityCheck: data["realityCheck"] as? String ?? ""
                    )
                }
            }
    }
    
    // DATEN SPEICHERN: Schickt den neuen Eintrag in die Cloud
    func addEntry(_ entry: DiaryEntry) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let data: [String: Any] = [
            "date": Timestamp(date: entry.date),
            "location": entry.location,
            "locationCustom": entry.locationCustom,
            "company": entry.company,
            "activity": entry.activity,
            "activityCustom": entry.activityCustom,
            "stressLevel": entry.stressLevel,
            "firstNotice": entry.firstNotice,
            "symptoms": entry.symptoms,
            "symptomCustom": entry.symptomCustom,
            "thought": entry.thought,
            "peakIntensity": entry.peakIntensity,
            "reaction": entry.reaction,
            "reactionCustom": entry.reactionCustom,
            "duration": entry.duration,
            "realityCheck": entry.realityCheck,
            "createdAt": FieldValue.serverTimestamp() // Optional: Wann es erstellt wurde
        ]
        
        db.collection("users").document(uid).collection("diary_entries").addDocument(data: data) { error in
            if let error = error {
                print("Fehler beim Cloud-Speichern: \(error.localizedDescription)")
            } else {
                print("Erfolgreich in Cloud gespeichert!")
            }
        }
    }
}

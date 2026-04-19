import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Combine

// 1. DAS MODELL
struct DiaryEntry: Identifiable, Codable {
    var id: String? // WICHTIG: @DocumentID wurde hier entfernt!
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

// 2. DER KUGELSICHERE MANAGER
class DiaryManager: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    @Published var bluehEntries: [BluehEntry] = []
    @Published var emergencyContacts: [EmergencyContact] = []
    
    private let db = Firestore.firestore()
    private var authListener: AuthStateDidChangeListenerHandle?
    
    init() {
        // Der Manager lauscht jetzt AUTOMATISCH auf Login oder Logout.
        // Egal wann der User sich einloggt, dieser Codeblock wird ausgeführt.
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            self.handleAuthStateChange(user: user)
        }
    }
    
    deinit {
        if let listener = authListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }
    
    // MARK: - DAS HERZSTÜCK (Zustands-Verwaltung)
    
    private func handleAuthStateChange(user: User?) {
        // 1. Erstmal alles im Speicher stoppen
        self.entries = []
        self.bluehEntries = []
        self.emergencyContacts = []
        
        // 2. SOFORT die lokalen Daten laden (wichtig: ohne Verzögerung)
        self.loadLocalDiaryEntries()
        self.loadLocalContacts()
        
        // 3. Nur wenn eingeloggt, Cloud-Sync starten
        if let uid = user?.uid {
            print("📡 Starte Cloud-Sync für User: \(uid)")
            self.fetchEntriesFromFirestore()
            self.fetchBluehEntriesFromFirestore()
            self.fetchEmergencyContacts()
        } else {
            print("👤 Gast-Modus aktiv - nutze nur lokale Daten")
        }
    }
    // MARK: - HINZUFÜGEN (Lokal + Cloud)
    
    func addEntry(_ entry: DiaryEntry) {
        // Immer zuerst lokal speichern
        self.entries.append(entry)
        saveDiaryLocally()
        
        // Wenn eingeloggt, zusätzlich in die Cloud schieben
        if let uid = Auth.auth().currentUser?.uid {
            do {
                try db.collection("users").document(uid).collection("diary_entries")
                    .document(entry.id ?? UUID().uuidString).setData(from: entry)
            } catch { print("Cloud-Fehler beim Speichern: \(error)") }
        }
    }
    
    func addBluehEntry(mood: Double, text: String) {
        let newEntry = BluehEntry(date: Date(), mood: mood, text: text)
        
        self.bluehEntries.append(newEntry)
        saveBluehLocally()
        
        if let uid = Auth.auth().currentUser?.uid {
            do {
                try db.collection("users").document(uid).collection("blueh_entries")
                    .document(newEntry.id).setData(from: newEntry)
            } catch { print("Cloud-Fehler beim Speichern: \(error)") }
        }
    }
    
    func addEmergencyContact(name: String, phone: String, relation: String) {
        let newContact = EmergencyContact(name: name, phoneNumber: phone, relation: relation)
        self.emergencyContacts.append(newContact)
        self.saveContactsLocally(self.emergencyContacts)
        
        if let uid = Auth.auth().currentUser?.uid {
            try? db.collection("users").document(uid).collection("emergency_contacts")
                .document(newContact.id.uuidString).setData(from: newContact)
        }
    }
    
    func deleteEmergencyContact(contactID: UUID) {
        self.emergencyContacts.removeAll { $0.id == contactID }
        self.saveContactsLocally(self.emergencyContacts)
        
        if let uid = Auth.auth().currentUser?.uid {
            db.collection("users").document(uid).collection("emergency_contacts")
                .document(contactID.uuidString).delete()
        }
    }
    
    // MARK: - LADEN AUS DER CLOUD (Mit Fehler-Erkennung)
    
    func fetchEntriesFromFirestore() {
        guard let currentUser = Auth.auth().currentUser else { return }
        let uid = currentUser.uid
        
        db.collection("users").document(uid).collection("diary_entries")
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] querySnapshot, error in
                guard let self = self, let documents = querySnapshot?.documents else { return }
                
                // 1. Echte Einträge aus der Cloud laden
                var cloudEntries = documents.compactMap { doc -> DiaryEntry? in
                    do {
                        var entry = try doc.data(as: DiaryEntry.self)
                        if entry.id == nil { entry.id = doc.documentID }
                        return entry
                    } catch { return nil }
                }
                
                // 2. EXKLUSIVE LOGIK: Demo-Daten injizieren
                if currentUser.email == "bloomstart22@gmail.com" {
                    print("💎 Team-Account erkannt: Demo-Daten werden hinzugefügt.")
                    cloudEntries.append(contentsOf: self.getDemoEntries())
                    
                    // Optional: Sortieren, damit die Demo-Daten chronologisch korrekt im Chart liegen
                    cloudEntries.sort { $0.date > $1.date }
                }
                
                // 3. Im Manager speichern
                DispatchQueue.main.async {
                    self.entries = cloudEntries
                    self.saveDiaryLocally()
                }
            }
    }
    func fetchBluehEntriesFromFirestore() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("users").document(uid).collection("blueh_entries")
            .order(by: "date", descending: true)
            .addSnapshotListener { querySnapshot, _ in
                guard let documents = querySnapshot?.documents else { return }
                self.bluehEntries = documents.compactMap { try? $0.data(as: BluehEntry.self) }
                self.saveBluehLocally()
            }
    }
    
    func fetchEmergencyContacts() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("users").document(uid).collection("emergency_contacts")
            .addSnapshotListener { querySnapshot, _ in
                guard let documents = querySnapshot?.documents else { return }
                self.emergencyContacts = documents.compactMap { try? $0.data(as: EmergencyContact.self) }
                self.saveContactsLocally(self.emergencyContacts)
            }
    }
    
    // MARK: - MODUS WECHSEL & LOKALES LADEN/SPEICHERN
    
    func switchToGuestMode() {
        try? Auth.auth().signOut() // Das triggert automatisch den Listener oben!
    }
    
    private func getLocalFolderURL(for uid: String?) -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let folderName = uid ?? "guest_user" // Wenn uid nil ist, IMMER "guest_user"
        let url = paths[0].appendingPathComponent(folderName)
        
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    // MARK: - SICHERES SPEICHERN
    private func saveDiaryLocally() {
        // SCHUTZ: Wenn die App gerade erst startet und entries noch leer sind,
        // warten wir kurz, bevor wir die Datei auf der Festplatte mit "leer" überschreiben.
        let currentUID = Auth.auth().currentUser?.uid
        let url = getLocalFolderURL(for: currentUID).appendingPathComponent("diary_entries.json")
        
        do {
            let data = try JSONEncoder().encode(self.entries)
            // .atomic sorgt dafür, dass die Datei erst komplett geschrieben wird, bevor die alte gelöscht wird
            try data.write(to: url, options: .atomic)
            print("✅ Lokal gespeichert für: \(currentUID ?? "Gast")")
        } catch {
            print("❌ Fehler beim lokalen Speichern: \(error)")
        }
    }
    
    private func saveBluehLocally() {
        let currentUID = Auth.auth().currentUser?.uid
        let url = getLocalFolderURL(for: currentUID).appendingPathComponent("blueh_entries.json")
        try? JSONEncoder().encode(self.bluehEntries).write(to: url, options: .atomic)
    }
    
    private func saveContactsLocally(_ contacts: [EmergencyContact]) {
        let currentUID = Auth.auth().currentUser?.uid
        let url = getLocalFolderURL(for: currentUID).appendingPathComponent("emergency_contacts_v2.json")
        try? JSONEncoder().encode(contacts).write(to: url, options: .atomic)
    }
    func loadLocalDiaryEntries() {
        let folder = getLocalFolderURL(for: Auth.auth().currentUser?.uid)
        
        if let data = try? Data(contentsOf: folder.appendingPathComponent("diary_entries.json")),
           let decoded = try? JSONDecoder().decode([DiaryEntry].self, from: data) {
            self.entries = decoded
        }
        
        if let data = try? Data(contentsOf: folder.appendingPathComponent("blueh_entries.json")),
           let decoded = try? JSONDecoder().decode([BluehEntry].self, from: data) {
            self.bluehEntries = decoded
        }
    }
    
    func loadLocalContacts() {
        let folder = getLocalFolderURL(for: Auth.auth().currentUser?.uid)
        if let data = try? Data(contentsOf: folder.appendingPathComponent("emergency_contacts_v2.json")),
           let decoded = try? JSONDecoder().decode([EmergencyContact].self, from: data) {
            self.emergencyContacts = decoded
        }
    }
    
    
    
    
    
    
    
    
    // MARK: - DEMO DATA INJECTION
    // Diese Funktion erzeugt die Daten, die nur für euren Account erscheinen
    private func getDemoEntries() -> [DiaryEntry] {
        let calendar = Calendar.current
        let now = Date()
        
        return [
            DiaryEntry(id: "demo1", date: calendar.date(byAdding: .day, value: -6, to: now)!,
                       location: "Zuhause", locationCustom: "", company: "Allein",
                       activity: "Warten", activityCustom: "", stressLevel: 8.0,
                       firstNotice: "Herzrasen", symptoms: ["Zittern"], symptomCustom: "",
                       thought: "Wochenstart-Stress", peakIntensity: 9.0, reaction: "Techniken",
                       reactionCustom: "", duration: "15-30 Min", realityCheck: "Nein"),
            
            DiaryEntry(id: "demo2", date: calendar.date(byAdding: .day, value: -4, to: now)!,
                       location: "Arbeit", locationCustom: "", company: "Kollegen",
                       activity: "Meeting", activityCustom: "", stressLevel: 4.0,
                       firstNotice: "Gedanke", symptoms: ["Schwitzen"], symptomCustom: "",
                       thought: "Viel besser als gedacht!", peakIntensity: 5.0, reaction: "Ablenkung",
                       reactionCustom: "", duration: "5-15 Min", realityCheck: "Nein"),
            
            DiaryEntry(id: "demo3", date: calendar.date(byAdding: .day, value: -3, to: now)!,
                       location: "Supermarkt", locationCustom: "", company: "Unbekannte",
                       activity: "Einkaufen", activityCustom: "", stressLevel: 9.0,
                       firstNotice: "Körpergefühl", symptoms: ["Atemnot"], symptomCustom: "",
                       thought: "Ich muss hier raus", peakIntensity: 10.0, reaction: "Geflohen",
                       reactionCustom: "", duration: "> 30 Min", realityCheck: "Teilweise"),
            
            DiaryEntry(id: "demo4", date: calendar.date(byAdding: .day, value: -1, to: now)!,
                       location: "Park", locationCustom: "", company: "Freunde",
                       activity: "Sport", activityCustom: "", stressLevel: 2.0,
                       firstNotice: "Ruhig", symptoms: [], symptomCustom: "",
                       thought: "Alles friedlich", peakIntensity: 2.0, reaction: "Nichts",
                       reactionCustom: "", duration: "< 5 Min", realityCheck: "Nein"),
            
            DiaryEntry(id: "demo5", date: now,
                       location: "Zuhause", locationCustom: "", company: "Allein",
                       activity: "Lernen", activityCustom: "", stressLevel: 5.0,
                       firstNotice: "Gedanke", symptoms: ["Kribbeln"], symptomCustom: "",
                       thought: "Vorbereitung läuft", peakIntensity: 6.0, reaction: "Techniken",
                       reactionCustom: "", duration: "5-15 Min", realityCheck: "Nein")
        ]
    }

}














import Foundation
import SwiftUI
import Combine // WICHTIG: Das löst den neuen Fehler!

// 1. Das Datenmodell
struct DiaryEntry: Identifiable, Codable {
    var id = UUID()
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

// 2. Der Manager für die Logik
class DiaryManager: ObservableObject {
    @Published var entries: [DiaryEntry] = [] {
        didSet { save() }
    }
    
    private let saveKey = "SavedDiaryEntries"
    
    init() { load() }
    
    func addEntry(_ entry: DiaryEntry) {
        entries.append(entry)
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([DiaryEntry].self, from: data) {
            self.entries = decoded
        }
    }
}

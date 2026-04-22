import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Combine


struct BluehEntry: Identifiable, Codable {
    var id: String = UUID().uuidString
    let date: Date
    let mood: Double
    let promptQuestion: String // Die zufällige Frage
    let promptAnswer: String   // Die Antwort des Users darauf
    let freeText: String       // Die Freie Seite
}

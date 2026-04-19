import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Combine


struct BluehEntry: Identifiable, Codable {
    var id: String = UUID().uuidString
    let date: Date
    let mood: Double // Wie gut ging es dir? 0-10
    let text: String // Das freie Schreiben
}

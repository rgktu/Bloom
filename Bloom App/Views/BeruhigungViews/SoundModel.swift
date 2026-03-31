//
//  SoundModel.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import Foundation
import SwiftUI

// Durch 'Equatable' weiß Xcode jetzt, wie man zwei Sounds vergleicht.
// Das löst den Fehler in der 'animation'-Zeile deiner Hauptansicht.
struct Sound: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let fileName: String     // Name für interne Sounds (z.B. "bird")
    let icon: String         // SF Symbol Name
    var fileURL: URL? = nil  // Pfad für vom Nutzer importierte MP3s
    
    // Damit Equatable bei einem UUID korrekt funktioniert
    static func == (lhs: Sound, rhs: Sound) -> Bool {
        return lhs.id == rhs.id
    }
}

struct UserImage: Identifiable {
    let id = UUID()
    let image: Image
    let category: String
}

//
//  SoundModel.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import Foundation

struct Sound: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let fileName: String     // Name für interne Sounds (z.B. "bird")
    let icon: String         // SF Symbol Name
    var fileURL: URL? = nil  // Pfad für vom Nutzer importierte MP3s
}

import SwiftUI

struct UserImage: Identifiable {
    let id = UUID()
    let image: Image
    let category: String
}

//
//  SoundModel.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import Foundation
import SwiftUI


struct Sound: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let fileName: String
    let icon: String
    var fileURL: URL? = nil
    
    
    static func == (lhs: Sound, rhs: Sound) -> Bool {
        return lhs.id == rhs.id
    }
}

struct UserImage: Identifiable {
    let id = UUID()
    let image: Image
    let category: String
}

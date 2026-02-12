//
//  UserSettings.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//

import SwiftUI
import Combine

class UserSettings: ObservableObject {
    @Published var name: String = "Benutzer"
    @Published var email: String = ""
    @Published var passwort: String = ""
}

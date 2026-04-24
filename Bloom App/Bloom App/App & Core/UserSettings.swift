import SwiftUI
import Combine
import FirebaseAuth

class UserSettings: ObservableObject {
    
    @AppStorage("user_name") var name: String = "Benutzer"
    @AppStorage("user_email") var email: String = ""
    @AppStorage("user_passwort") var passwort: String = ""
    
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @AppStorage("isGuest") var isGuest: Bool = false
    
    @Published var profileImageURL: String = ""
    
    @Published var lastImageUpdate: Double = Date().timeIntervalSince1970
    
    var userId: String? {
        return Auth.auth().currentUser?.uid
    }
    
    init() {
        if let user = Auth.auth().currentUser {
            self.isLoggedIn = true
            self.isGuest = false
            self.email = user.email ?? ""
        }
    }
    
    func reset() {
        self.isLoggedIn = false
        self.isGuest = false
        self.name = "Benutzer"
        self.email = ""
        self.passwort = ""
        self.profileImageURL = ""
        self.lastImageUpdate = Date().timeIntervalSince1970
    }
}

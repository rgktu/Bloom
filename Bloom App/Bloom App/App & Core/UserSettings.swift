import SwiftUI
import Combine
import FirebaseAuth

class UserSettings: ObservableObject {
    
    // MARK: - Gespeicherte Eigenschaften (UserDefaults)
    // Diese Daten bleiben auf dem Handy gespeichert
    
    @AppStorage("user_name") var name: String = "Benutzer"
    @AppStorage("user_email") var email: String = ""
    @AppStorage("user_passwort") var passwort: String = ""
    
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @AppStorage("isGuest") var isGuest: Bool = false
    
    // NEU: Diese Zeile ist entscheidend, um den Fehler in der ContentView zu beheben!
    // Wir nutzen hier kein @AppStorage, da die URL meist zu lang ist oder
    // sich oft ändert – @Published reicht hier völlig aus.
    @Published var profileImageURL: String = ""
    
    // NEU: Ein Zeitstempel, um Updates in der Profil-View zu erzwingen
    @Published var lastImageUpdate: Double = Date().timeIntervalSince1970
    
    // MARK: - Dynamische Eigenschaften
    var userId: String? {
        return Auth.auth().currentUser?.uid
    }
    
    // MARK: - Initialisierung
    init() {
        if let user = Auth.auth().currentUser {
            self.isLoggedIn = true
            self.isGuest = false
            self.email = user.email ?? ""
            // Hier könnte man beim Start auch ein initiales Laden anstoßen,
            // aber das macht unsere ContentView ja bereits über .onAppear.
        }
    }
    
    // MARK: - Hilfsfunktionen
    func reset() {
        self.isLoggedIn = false
        self.isGuest = false
        self.name = "Benutzer"
        self.email = ""
        self.passwort = ""
        self.profileImageURL = "" // Auch das Bild beim Logout leeren
        self.lastImageUpdate = Date().timeIntervalSince1970
    }
}

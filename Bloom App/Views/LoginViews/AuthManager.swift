import Foundation
import FirebaseAuth
import FirebaseFirestore
import SwiftUI

class AuthManager {
    static let shared = AuthManager()
    
    // Initialisierung der Firestore-Datenbank
    private let db = Firestore.firestore()
    
    // Zugriff auf den aktuellen Firebase-User
    var currentUser: User? {
        return Auth.auth().currentUser
    }
    
    // Hilfsvariable für die ID
    var currentUserID: String? {
        return currentUser?.uid
    }
    
    // MARK: - User Daten laden (Vollständig)
    // Diese Funktion muss INNERHALB der Klasse stehen
    func fetchFullUserData(uid: String, completion: @escaping ([String: Any]?) -> Void) {
        db.collection("users").document(uid).getDocument { snapshot, error in
            if let error = error {
                print("Fehler beim Laden der Daten: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = snapshot?.data() else {
                completion(nil)
                return
            }
            
            completion(data)
        }
    }
    
    // MARK: - Registrieren
    func registerUser(email: String, password: String, name: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            guard let user = result?.user else {
                completion(false, "Benutzer konnte nicht erstellt werden.")
                return
            }
            
            let userData: [String: Any] = [
                "uid": user.uid,
                "name": name,
                "email": email,
                "createdAt": Timestamp(date: Date())
            ]
            
            self.db.collection("users").document(user.uid).setData(userData) { error in
                if let error = error {
                    completion(false, "Datenbank-Fehler: \(error.localizedDescription)")
                } else {
                    completion(true, nil)
                }
            }
        }
    }
    
    // MARK: - Login
    func loginUser(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            completion(true, nil)
        }
    }
    
    // MARK: - Logout
    func logout(settings: UserSettings) {
        do {
            try Auth.auth().signOut()
            settings.isLoggedIn = false
            settings.isGuest = false
            settings.name = "Benutzer"
            settings.profileImageURL = "" // Wichtig: Auch das Bild zurücksetzen
        } catch {
            print("Fehler beim Logout: \(error.localizedDescription)")
        }
    }
}

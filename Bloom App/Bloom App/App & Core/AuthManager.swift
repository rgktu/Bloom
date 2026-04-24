import Foundation
import FirebaseAuth
import FirebaseFirestore
import SwiftUI

class AuthManager {
    static let shared = AuthManager()
    
    private let db = Firestore.firestore()
    
    var currentUser: User? {
        return Auth.auth().currentUser
    }
    var currentUserID: String? {
        return currentUser?.uid
    }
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
    func loginUser(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            completion(true, nil)
        }
    }
    func logout(settings: UserSettings) {
        do {
            try Auth.auth().signOut()
            settings.isLoggedIn = false
            settings.isGuest = false
            settings.name = "Benutzer"
            settings.profileImageURL = ""
        } catch {
            print("Fehler beim Logout: \(error.localizedDescription)")
        }
    }
}

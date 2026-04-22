import Foundation

struct UserMedia: Codable, Identifiable {
    var id = UUID()
    let fileName: String // Speichert "name.jpg" ODER "https://res.cloudinary.com/..."
    let title: String
    let type: MediaType
    
    enum MediaType: String, Codable {
        case image, sound
    }
    
    // Hilfsfunktion: Liefert die korrekte URL, egal ob lokal oder Cloud
    func getURL(for userID: String) -> URL? {
        if fileName.lowercased().hasPrefix("http") {
            return URL(string: fileName)
        }
        
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let userFolder = paths[0].appendingPathComponent(userID)
        return userFolder.appendingPathComponent(fileName)
    }
}

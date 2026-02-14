import SwiftUI

@main
struct Bloom_AppApp: App {
    @StateObject private var settings = UserSettings()

    init() {
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
        }
    }
}

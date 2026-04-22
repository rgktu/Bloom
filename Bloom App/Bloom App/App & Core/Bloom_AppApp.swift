//
//  Bloom_AppApp.swift
//  Bloom App
//
//

import SwiftUI
import FirebaseCore // Wichtig für die Datenbank

// AppDelegate für die Firebase-Initialisierung
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct Bloom_AppApp: App {
    // AppDelegate einbinden
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // Instanzen der Manager erstellen
    @StateObject private var settings = UserSettings()
    @StateObject private var diaryManager = DiaryManager()
    @StateObject private var mediaManager = MediaManager()

    var body: some Scene {
        WindowGroup {
            SplashView() // <-- Hier starten wir jetzt mit dem Splash Screen
                .environmentObject(settings)
                .environmentObject(diaryManager)
                .environmentObject(mediaManager)
        }
    }
}

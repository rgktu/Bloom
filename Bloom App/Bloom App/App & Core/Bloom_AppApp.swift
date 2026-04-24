//
//  Bloom_AppApp.swift
//  Bloom App
//
//

import SwiftUI
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct Bloom_AppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    @StateObject private var settings = UserSettings()
    @StateObject private var diaryManager = DiaryManager()
    @StateObject private var mediaManager = MediaManager()

    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(settings)
                .environmentObject(diaryManager)
                .environmentObject(mediaManager)
        }
    }
}

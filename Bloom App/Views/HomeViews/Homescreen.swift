//
//  Homescreen.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//


import SwiftUI

struct Homescreen: View {
    @State private var animateGradient = false
    @State private var selectedTab = "house"
    @State private var showSOS = false
    
    // ✅ Zugriff auf die globalen Daten
    @EnvironmentObject var settings: UserSettings
    
    @Binding var path: NavigationPath
    
    var body: some View {
        ZStack(alignment: .bottom) {
            backgroundLayer
            
            VStack(spacing: 0) {
                contentSwitcher
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            CustomTabBar(selectedTab: $selectedTab, showSOS: $showSOS)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showSOS) {
            SOSStartView(isPresented: $showSOS, selectedTab: $selectedTab)
        }
    }
    
    // ... (Hintergrund-Layer bleibt gleich)
    private var backgroundLayer: some View {
        LinearGradient(
            colors: [
                Color(red: 10/255, green: 20/255, blue: 40/255),
                Color(red: 20/255, green: 40/255, blue: 80/255),
                Color(red: 15/255, green: 30/255, blue: 60/255)
            ],
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 5.0).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }
    
    @ViewBuilder
    private var contentSwitcher: some View {
        switch selectedTab {
        case "house":
            ScrollView(showsIndicators: false) {
                mainHomeContent
                Color.clear.frame(height: 150)
            }
        case "movement":
            Text("Bewegung View") // Platzhalter oder deine View
        case "wind":
            Text("Atemübung View") // Platzhalter oder deine View
        case "person":
            Profil(path: $path)
                .transition(.opacity)
        default:
            EmptyView()
        }
    }
    
    private var mainHomeContent: some View {
        VStack(spacing: 30) {
            // ✅ DYNAMISCHE BEGRÜSSUNG: Nutzt jetzt den Namen oder "Benutzer"
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hallo \(settings.name.isEmpty ? "Benutzer" : settings.name)!")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                    Text("Schön, dass du da bist.")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.6))
                }
                Spacer()
            }
            .padding(.horizontal, 25)
            .padding(.top, 10)
            
            MainCircleButton()
            
            VStack(alignment: .leading, spacing: 20) {
                Text("Übersicht")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 25)
                
                HStack(spacing: 15) {
                    FavoriteCard(icon: "chart.bar.fill", title: "Statistiken")
                    FavoriteCard(icon: "calendar", title: "Kalender")
                }
                .padding(.horizontal, 25)
                
                BeruhigungCard(icon: "moon.stars.fill", title: "Beruhigung")
                    .padding(.horizontal, 25)
            }
        }
    }
}

// ... (Restliche UI-Komponenten wie BeruhigungCard, FavoriteCard etc. bleiben wie sie sind)
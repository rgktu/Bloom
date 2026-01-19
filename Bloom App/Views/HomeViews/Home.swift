//
//  Home.swift
//  Bloom App
//
//  Created by Göktu on 18.01.26.
//

import SwiftUI

struct Homescreen: View {
    @State private var animateGradient = false
    @State private var selectedTab = "house"
    // NEU: State für das SOS-Fenster
    @State private var showSOS = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // 1. Hintergrund-Ebene
                backgroundLayer
                
                // 2. Inhalts-Ebene
                VStack(spacing: 0) {
                    contentSwitcher
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // 3. UI-Ebene (Tab Bar)
                // ÄNDERUNG: showSOS Binding übergeben
                CustomTabBar(selectedTab: $selectedTab, showSOS: $showSOS)
            }
            .ignoresSafeArea(.container, edges: .bottom)
            // NEU: Das SOS Fenster als Overlay über die gesamte App
            .fullScreenCover(isPresented: $showSOS) {
                SOSStartView(isPresented: $showSOS, selectedTab: $selectedTab)
            }
        }
    }
    
    // MARK: - Subviews
    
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
                Color.clear.frame(height: 150) // Platzhalter für TabBar
            }
        case "movement":
            Bewegung()
                .transition(.opacity)
        case "wind":
            AtemuebungView(selectedTab: $selectedTab)
                .transition(.opacity)
        case "person":
            Profil()
                .transition(.opacity)
        default:
            EmptyView()
        }
    }
    
    private var mainHomeContent: some View {
        VStack(spacing: 30) {
            // Begrüßung
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hallo Max!")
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
            
            // Zentraler Button
            MainCircleButton()
            
            // Bereich: Übersicht & Navigation
            VStack(alignment: .leading, spacing: 20) {
                Text("Übersicht")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 25)
                
                // Obere zwei Karten (Statistiken & Kalender)
                HStack(spacing: 15) {
                    NavigationLink(destination: Statistiken()) {
                        FavoriteCard(icon: "chart.bar.fill", title: "Statistiken")
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    NavigationLink(destination: Kalender()) {
                        FavoriteCard(icon: "calendar", title: "Kalender")
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 25)
                
                // Untere Karte (Beruhigung)
                NavigationLink(destination: Beruhigung()) {
                    BeruhigungCard(icon: "moon.stars.fill", title: "Beruhigung")
                        .padding(.horizontal, 25)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

// MARK: - UI Komponenten (Karten & Buttons) - Unverändert

struct BeruhigungCard: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
            }
            
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(20)
        .background(Color.white.opacity(0.07))
        .cornerRadius(24)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

struct FavoriteCard: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 15) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }
                
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.07))
        .cornerRadius(24)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

struct MainCircleButton: View {
    var body: some View {
        ZStack {
            Circle().fill(Color.blue.opacity(0.15)).frame(width: 300, height: 300).blur(radius: 20)
            Circle().fill(LinearGradient(colors: [Color(red: 35/255, green: 75/255, blue: 155/255), Color(red: 20/255, green: 45/255, blue: 100/255)], startPoint: .top, endPoint: .bottom))
                .frame(width: 260, height: 260)
                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
            VStack(spacing: 15) {
                Image(systemName: "book.fill").font(.system(size: 85))
                Text("Blühungstagebuch").font(.system(size: 24, weight: .bold))
            }
            .foregroundColor(.white)
        }
    }
}

// MARK: - Tab Bar Komponenten

struct CustomTabBar: View {
    @Binding var selectedTab: String
    // NEU: Binding für SOS Zustand
    @Binding var showSOS: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                TabBarIcon(icon: selectedTab == "house" ? "house.fill" : "house", isActive: selectedTab == "house")
                    .onTapGesture { withAnimation { selectedTab = "house" } }
                
                TabBarIcon(icon: "figure.walk", isActive: selectedTab == "movement")
                    .onTapGesture { withAnimation { selectedTab = "movement" } }
                
                Spacer().frame(width: 90)
                
                TabBarIcon(icon: "wind", isActive: selectedTab == "wind")
                    .onTapGesture { withAnimation { selectedTab = "wind" } }
                
                TabBarIcon(icon: selectedTab == "person" ? "person.fill" : "person", isActive: selectedTab == "person")
                    .onTapGesture { withAnimation { selectedTab = "person" } }
            }
            .padding(.top, 22)
            .padding(.bottom, 38)
            .background(Color(red: 5/255, green: 11/255, blue: 26/255))
            
            // ÄNDERUNG: Button setzt showSOS auf true
            Button(action: {
                withAnimation(.spring()) {
                    showSOS = true
                }
            }) {
                ZStack {
                    Circle()
                        .fill(Color(red: 5/255, green: 11/255, blue: 26/255))
                        .frame(width: 98, height: 98)
                    Circle()
                        .fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 84, height: 84)
                        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
                    Image(systemName: "staroflife.fill")
                        .font(.system(size: 44, weight: .black))
                        .foregroundColor(.white)
                }
            }
            .offset(y: -48)
        }
    }
}

struct TabBarIcon: View {
    let icon: String
    let isActive: Bool
    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 30, weight: .semibold))
            .foregroundColor(isActive ? Color(red: 65/255, green: 105/255, blue: 225/255) : Color.white.opacity(0.3))
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
    }
}

#Preview {
    Homescreen()
        .preferredColorScheme(.dark)
}

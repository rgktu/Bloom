import SwiftUI

struct Homescreen: View {
    @State private var animateGradient = false
    @State private var selectedTab = "house"
    @State private var showSOS = false
    
    @EnvironmentObject var settings: UserSettings
    @Binding var path: NavigationPath
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                // 1. Animierter Hintergrund
                backgroundLayer
                
                // 2. Haupt-Content
                VStack(spacing: 0) {
                    contentSwitcher
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // 3. Eigene TabBar (liegt ganz unten)
                CustomTabBar(selectedTab: $selectedTab, showSOS: $showSOS)
            }
            .ignoresSafeArea(.container, edges: .bottom) // Lässt TabBar-Hintergrund in den unteren Rand fließen
            .navigationBarHidden(true)
            .navigationDestination(for: String.self) { view in
                switch view {
                case "Diary":
                    DiarySelectionView(path: $path)
                case "Bluehtagebuch":
                    BluehtagebuchView()
                case "Nachklang":
                    DiaryEntryView()
                case "Statistiken":
                    Statistiken()
                case "Kalender":
                    KalenderAuswertung()
                case "Beruhigung":
                    Beruhigung()
                default:
                    EmptyView()
                }
            }
        }
        .fullScreenCover(isPresented: $showSOS) {
            SOSStartView(isPresented: $showSOS, selectedTab: $selectedTab)
        }
    }
    
    // MARK: - Hintergrund-Ebene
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
    
    // MARK: - Content-Steuerung
    @ViewBuilder
    private var contentSwitcher: some View {
        switch selectedTab {
        case "house":
            ScrollView(showsIndicators: false) {
                mainHomeContent
                Color.clear.frame(height: 110) // Puffer, damit Content nicht hinter TabBar verschwindet
            }
        case "movement":
            Bewegung()
                .transition(.opacity)
        case "wind":
            AtemuebungView(selectedTab: $selectedTab)
                .transition(.opacity)
        case "person":
            Profil(path: $path)
                .transition(.opacity)
        default:
            EmptyView()
        }
    }
    
    // MARK: - Home-Inhalt
    private var mainHomeContent: some View {
        VStack(spacing: 30) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hallo \(settings.name)!")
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
            
            Button(action: { path.append("Diary") }) {
                MainCircleButton()
            }
            .buttonStyle(PlainButtonStyle())
            
            VStack(alignment: .leading, spacing: 20) {
                Text("Übersicht")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 25)
                
                HStack(spacing: 15) {
                    Button(action: { path.append("Statistiken") }) {
                        FavoriteCard(icon: "chart.bar.fill", title: "Statistiken")
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Button(action: { path.append("Kalender") }) {
                        FavoriteCard(icon: "calendar", title: "Kalender")
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 25)
                
                Button(action: { path.append("Beruhigung") }) {
                    BeruhigungCard(icon: "moon.stars.fill", title: "Beruhigung")
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 25)
            }
        }
    }
}

// MARK: - UI KOMPONENTEN

struct CustomTabBar: View {
    @Binding var selectedTab: String
    @Binding var showSOS: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Die eigentliche Leiste
            HStack(spacing: 0) {
                TabBarIcon(icon: selectedTab == "house" ? "house.fill" : "house", isActive: selectedTab == "house")
                    .onTapGesture { withAnimation { selectedTab = "house" } }
                
                TabBarIcon(icon: "figure.walk", isActive: selectedTab == "movement")
                    .onTapGesture { withAnimation { selectedTab = "movement" } }
                
                Spacer().frame(width: 90) // Platz für den SOS Button
                
                TabBarIcon(icon: "wind", isActive: selectedTab == "wind")
                    .onTapGesture { withAnimation { selectedTab = "wind" } }
                
                TabBarIcon(icon: selectedTab == "person" ? "person.fill" : "person", isActive: selectedTab == "person")
                    .onTapGesture { withAnimation { selectedTab = "person" } }
            }
            .padding(.top, 15)
            .padding(.bottom, 34) // Platziert die Icons oberhalb des Home-Indikators
            .background(Color(red: 5/255, green: 11/255, blue: 26/255))
            
            // SOS Button (schwebend)
            Button(action: { withAnimation(.spring()) { showSOS = true } }) {
                ZStack {
                    Circle()
                        .fill(Color(red: 5/255, green: 11/255, blue: 26/255))
                        .frame(width: 90, height: 90)
                    Circle()
                        .fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 78, height: 78)
                        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
                    Image(systemName: "staroflife.fill")
                        .font(.system(size: 40, weight: .black))
                        .foregroundColor(.white)
                }
            }
            .offset(y: -40) // Höhe des SOS Buttons angepasst
        }
    }
}

struct TabBarIcon: View {
    let icon: String
    let isActive: Bool
    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 26, weight: .semibold))
            .foregroundColor(isActive ? Color(red: 65/255, green: 105/255, blue: 225/255) : Color.white.opacity(0.3))
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
    }
}

struct MainCircleButton: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.blue.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 20)
            
            Circle()
                .fill(LinearGradient(
                    colors: [Color(red: 35/255, green: 75/255, blue: 155/255), Color(red: 20/255, green: 45/255, blue: 100/255)],
                    startPoint: .top, endPoint: .bottom
                ))
                .frame(width: 260, height: 260)
                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                .shadow(color: .black.opacity(0.4), radius: 25, x: 0, y: 15)
            
            VStack(spacing: 15) {
                Image(systemName: "book.fill")
                    .font(.system(size: 85))
                    .foregroundStyle(.white)
                    .shadow(color: .blue.opacity(0.5), radius: 10)
                Text("Tagebucheintrag")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
}

struct BeruhigungCard: View {
    let icon: String
    let title: String
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 48, height: 48)
                Image(systemName: icon).font(.system(size: 22)).foregroundColor(.white)
            }
            Text(title).font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.3))
        }
        .padding(20).background(Color.white.opacity(0.07)).cornerRadius(24)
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
                    Image(systemName: icon).font(.system(size: 22)).foregroundColor(.white)
                }
                Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(.white)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.3))
        }
        .padding(20).frame(maxWidth: .infinity).background(Color.white.opacity(0.07)).cornerRadius(24)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

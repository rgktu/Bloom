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
                // 1. Hintergrund
                backgroundLayer
                
                // 2. Content
                VStack(spacing: 0) {
                    contentSwitcher
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // 3. TabBar
                CustomTabBar(selectedTab: $selectedTab, showSOS: $showSOS)
            }
            .ignoresSafeArea(.container, edges: .bottom)
            .navigationBarHidden(true)
            .navigationDestination(for: String.self) { view in
                switch view {
                case "Diary": DiarySelectionView(path: $path)
                case "Bluehtagebuch": DiaryView()
                case "Nachklang": DiaryEntryView()
                case "Statistiken": Statistiken()
                case "Kalender": KalenderAuswertung()
                case "Beruhigung": Beruhigung()
                default: EmptyView()
                }
            }
        }
        .fullScreenCover(isPresented: $showSOS) {
            SOSStartView(isPresented: $showSOS, selectedTab: $selectedTab)
        }
    }
    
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
                Color.clear.frame(height: 110)
            }
        case "movement": Bewegung().transition(.opacity)
        case "wind": AtemuebungView(selectedTab: $selectedTab).transition(.opacity)
        case "person": Profil(path: $path).transition(.opacity)
        default: EmptyView()
        }
    }
    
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
            
            // TAGEBUCH BUTTON
            Button(action: {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                path.append("Diary")
            }) {
                MainCircleButton()
            }
            .buttonStyle(DiaryButtonStyle())
            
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


// MARK: - KORRIGIERTER 3D BUTTON (Mit Orbital-Schweben)
struct MainCircleButton: View {
    @State private var isPulsing = false
    // ✅ NEU: Zwei Variablen für die Kreisbewegung
    @State private var xOffset: CGFloat = 0
    @State private var yOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Aura Animation
            Circle()
                .stroke(Color.blue.opacity(0.4), lineWidth: 3)
                .frame(width: 275, height: 275)
                .scaleEffect(isPulsing ? 1.15 : 1.0)
                .opacity(isPulsing ? 0 : 0.6)
            
            // Hintergrund Glow
            Circle()
                .fill(Color.blue.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 20)
            
            // Button Körper
            Circle()
                .fill(LinearGradient(
                    colors: [
                        Color(red: 50/255, green: 100/255, blue: 240/255),
                        Color(red: 15/255, green: 35/255, blue: 90/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 260, height: 260)
                .shadow(color: .black.opacity(0.4), radius: 15, x: 0, y: 12)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.5
                        )
                        .offset(y: 1)
                        .padding(1)
                )
            
            VStack(spacing: 0) {
                
                // ✅ Fester Bereich für Logo
                ZStack {
                    Image("bloom_logo_white")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .scaleEffect(1.90)
                        .frame(width: 140, height: 140)
                        .shadow(color: .blue.opacity(0.5), radius: 12)
                        // ✅ NEU: Kombinierter Offset für die Kreisbahn
                        .offset(x: xOffset, y: yOffset)
                }
                .frame(height: 150)
                
                // Text bleibt stabil
                VStack(spacing: 4) {
                    Text("TAGEBUCH")
                        .font(.system(size: 15, weight: .bold))
                        .tracking(4)
                        .foregroundColor(.white.opacity(0.85))
                    
                    Text("Jetzt eintragen")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, -5)
            }
        }
        .onAppear {
            // Aura Wellen
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: false)) {
                isPulsing = true
            }
            
            // ✅ NEU: Sanftes Orbital-Schweben (minimaler Kreis)
            // Horizontale Bewegung
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                xOffset = 3
            }
            // Vertikale Bewegung (leicht versetzt für den Kreiseffekt)
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                yOffset = 4
            }
        }
    }
}

// MARK: - STYLES & PREVIEW
struct DiaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct Homescreen_Previews: PreviewProvider {
    static var previews: some View {
        Homescreen(path: .constant(NavigationPath()))
            .environmentObject(UserSettings())
            .preferredColorScheme(.dark)
    }
}

// MARK: - HILFSKOMPONENTEN
struct CustomTabBar: View {
    @Binding var selectedTab: String
    @Binding var showSOS: Bool
    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                TabBarIcon(icon: selectedTab == "house" ? "house.fill" : "house", isActive: selectedTab == "house").onTapGesture { withAnimation { selectedTab = "house" } }
                TabBarIcon(icon: "figure.walk", isActive: selectedTab == "movement").onTapGesture { withAnimation { selectedTab = "movement" } }
                Spacer().frame(width: 90)
                TabBarIcon(icon: "wind", isActive: selectedTab == "wind").onTapGesture { withAnimation { selectedTab = "wind" } }
                TabBarIcon(icon: selectedTab == "person" ? "person.fill" : "person", isActive: selectedTab == "person").onTapGesture { withAnimation { selectedTab = "person" } }
            }
            .padding(.top, 15).padding(.bottom, 34).background(Color(red: 5/255, green: 11/255, blue: 26/255))
            Button(action: { withAnimation(.spring()) { showSOS = true } }) {
                ZStack {
                    Circle().fill(Color(red: 5/255, green: 11/255, blue: 26/255)).frame(width: 90, height: 90)
                    Circle().fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom)).frame(width: 78, height: 78)
                    Image(systemName: "staroflife.fill").font(.system(size: 40, weight: .black)).foregroundColor(.white)
                }
            }.offset(y: -40)
        }
    }
}
struct TabBarIcon: View {
    let icon: String; let isActive: Bool
    var body: some View { Image(systemName: icon).font(.system(size: 26, weight: .semibold)).foregroundColor(isActive ? Color(red: 65/255, green: 105/255, blue: 225/255) : Color.white.opacity(0.3)).frame(maxWidth: .infinity).contentShape(Rectangle()) }
}
struct BeruhigungCard: View {
    let icon: String; let title: String
    var body: some View {
        HStack(spacing: 15) {
            ZStack { RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom)).frame(width: 48, height: 48); Image(systemName: icon).font(.system(size: 22)).foregroundColor(.white) }
            Text(title).font(.system(size: 18, weight: .bold)).foregroundColor(.white); Spacer(); Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.3))
        }
        .padding(20).background(Color.white.opacity(0.07)).cornerRadius(24).overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}
struct FavoriteCard: View {
    let icon: String; let title: String
    var body: some View {
        HStack { VStack(alignment: .leading, spacing: 15) { ZStack { RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [Color(red: 65/255, green: 105/255, blue: 225/255), Color(red: 45/255, green: 85/255, blue: 175/255)], startPoint: .top, endPoint: .bottom)).frame(width: 48, height: 48); Image(systemName: icon).font(.system(size: 22)).foregroundColor(.white) }; Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(.white) }; Spacer(); Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.3)) }
        .padding(20).frame(maxWidth: .infinity).background(Color.white.opacity(0.07)).cornerRadius(24).overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

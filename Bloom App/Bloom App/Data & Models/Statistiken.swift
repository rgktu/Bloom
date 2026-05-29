import SwiftUI
import FirebaseAuth

struct Statistiken: View {
    @EnvironmentObject var manager: DiaryManager
    @EnvironmentObject var settings: UserSettings
    
    let darkBG = Color(red: 0.03, green: 0.05, blue: 0.12)
    
    // FIX: Prüfen ob Nutzer wirklich eingeloggt ist (kein Gast)
    private var isLoggedIn: Bool {
        guard let user = Auth.auth().currentUser else { return false }
        return !user.isAnonymous
    }
    
    var body: some View {
        ZStack {
            darkBG.ignoresSafeArea()
            
            Circle()
                .fill(Color.blue.opacity(0.1))
                .frame(width: 400)
                .blur(radius: 80)
                .offset(x: -150, y: -200)
            
            if isLoggedIn {
                // FIX: Muster nur für eingeloggte Nutzer anzeigen
                statisticsContent
            } else {
                loginRequiredView
            }
        }
    }
    
    // FIX: Hinweis-View für nicht eingeloggte Nutzer
    private var loginRequiredView: some View {
        VStack(spacing: 30) {
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("NACHKLANG ANALYSE")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.gray)
                        .kerning(1.2)
                    Text("Muster erkennen")
                        .font(.system(size: 34, weight: .light))
                        .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.horizontal, 25)
            .padding(.top, 20)
            
            Spacer()
            
            VStack(spacing: 20) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.white.opacity(0.3))
                
                Text("Konto erforderlich")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Um deine Muster zu erkennen und Statistiken zu sehen, melde dich mit einem Konto an. Deine Einträge werden sicher gespeichert und sind nur für dich sichtbar.")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
    
    private var statisticsContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 35) {
                
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("NACHKLANG ANALYSE")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.gray)
                            .kerning(1.2)
                        Text("Muster erkennen")
                            .font(.system(size: 34, weight: .light))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.horizontal, 25)
                .padding(.top, 20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("SYMPTOME")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 25)
                    
                    ZenCloudView(entries: manager.entries)
                        .frame(height: 200)
                }
                
                VStack(alignment: .leading, spacing: 40) {
                    
                    StatGroup(title: "TÄTIGKEITEN", data: calculateTopTwo(for: \.activity))
                    
                    StatGroup(title: "HÄUFIGSTE ORTE", data: calculateTopTwo(for: \.location))
                    
                    StatGroup(title: "UMFELD", data: calculateTopTwo(for: \.company))
                    
                    StatGroup(title: "ERSTE ANZEICHEN", data: calculateTopTwo(for: \.firstNotice))
                    
                    StatGroup(title: "REAKTIONEN", data: calculateTopTwo(for: \.reaction))
                    
                    StatGroup(title: "TAGESZEIT", data: calculateTimeStats())
                }
                .padding(.horizontal, 25)
                
                Color.clear.frame(height: 120)
            }
        }
    }
    
    func calculateTopTwo(for keyPath: KeyPath<DiaryEntry, String>) -> [(name: String, count: Int, ratio: Double)] {
        let dict = Dictionary(grouping: manager.entries, by: { $0[keyPath: keyPath] })
            .filter { !$0.key.isEmpty && $0.key != "Etwas anderes" && $0.key != "Anderer Ort" }
        
        let sorted = dict.map { (name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
        
        if sorted.isEmpty { return [] }
        
        let maxCount = Double(sorted.first?.count ?? 1)
        return sorted.prefix(2).map { (name: $0.name, count: $0.count, ratio: Double($0.count) / maxCount) }
    }
    
    func calculateTimeStats() -> [(name: String, count: Int, ratio: Double)] {
        let hours = manager.entries.map { Calendar.current.component(.hour, from: $0.date) }
        var periods = ["Morgens": 0, "Mittags": 0, "Abends": 0, "Nachts": 0]
        
        for hour in hours {
            switch hour {
            case 5..<12: periods["Morgens"]! += 1
            case 12..<17: periods["Mittags"]! += 1
            case 17..<22: periods["Abends"]! += 1
            default: periods["Nachts"]! += 1
            }
        }
        
        let sorted = periods.filter { $0.value > 0 }.sorted { $0.value > $1.value }
        let maxCount = Double(sorted.first?.value ?? 1)
        return sorted.prefix(2).map { (name: $0.key, count: $0.value, ratio: Double($0.value) / maxCount) }
    }
}

struct ZenCloudView: View {
    let entries: [DiaryEntry]
    
    var body: some View {
        let stats = calculateSymptomStats()
        
        GeometryReader { geo in
            ZStack {
                if stats.isEmpty {
                    Text("Noch keine Daten vorhanden").foregroundColor(.gray).center()
                } else {
                    ForEach(Array(stats.enumerated()), id: \.offset) { i, stat in
                        ZenElement(name: stat.name, percent: stat.percent, index: i, bounds: geo.size)
                    }
                }
            }
        }
    }
    
    func calculateSymptomStats() -> [(name: String, percent: Int)] {
        let all = entries.flatMap { $0.symptoms }
        if all.isEmpty { return [] }
        let counts = Dictionary(grouping: all, by: { $0 })
        let total = Double(all.count)
        return counts.map { (name: $0.key, percent: Int((Double($0.value.count) / total) * 100)) }
            .sorted { $0.percent > $1.percent }
            .prefix(5).map { $0 }
    }
}

struct ZenElement: View {
    let name: String
    let percent: Int
    let index: Int
    let bounds: CGSize
    
    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0.6
    
    var body: some View {
        VStack(spacing: 4) {
            Text(name)
                .font(.system(size: index == 0 ? 28 : 18, weight: index == 0 ? .semibold : .regular))
                .foregroundColor(.white)
            Text("\(percent)%")
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .position(x: bounds.width * (index == 0 ? 0.5 : (index % 2 == 0 ? 0.25 : 0.75)),
                  y: bounds.height * (index == 0 ? 0.5 : (index < 3 ? 0.25 : 0.75)))
        .offset(y: yOffset)
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeInOut(duration: Double.random(in: 4...6)).repeatForever(autoreverses: true)) {
                yOffset = 15
                opacity = 1.0
            }
        }
    }
}

struct StatGroup: View {
    let title: String
    let data: [(name: String, count: Int, ratio: Double)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
                .kerning(1.1)
            
            if data.isEmpty {
                Text("Keine Einträge").foregroundColor(.white.opacity(0.2)).font(.caption)
            } else {
                ForEach(data, id: \.name) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(item.name)
                                .foregroundColor(.white)
                                .font(.system(size: 16))
                            Spacer()
                            Text("\(item.count) Einträge")
                                .foregroundColor(.gray)
                                .font(.system(size: 14))
                        }
                        
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.05))
                                    .frame(height: 6)
                                
                                Capsule()
                                    .fill(LinearGradient(
                                        colors: [Color(red: 0.3, green: 0.3, blue: 0.9), Color(red: 0.5, green: 0.2, blue: 0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing))
                                    .frame(width: geo.size.width * CGFloat(item.ratio), height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
    }
}

extension View {
    func center() -> some View {
        self.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

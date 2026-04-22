import SwiftUI
import Charts

// 1. DER SAUBERE KALENDER (Mit roten Punkten bei Attacken)
struct CleanCalendarView: View {
    @Binding var selectedDate: Date
    var entries: [DiaryEntry]
    
    let calendar = Calendar.current
    let daysOfWeek = ["MO", "DI", "MI", "DO", "FR", "SA", "SO"]
    
    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Text(selectedDate.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "de_DE"))))
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 20) {
                    Button(action: { changeMonth(by: -1) }) {
                        Image(systemName: "chevron.left").foregroundColor(.blue)
                    }
                    Button(action: { changeMonth(by: 1) }) {
                        Image(systemName: "chevron.right").foregroundColor(.blue)
                    }
                }
            }
            .padding(.horizontal, 10)
            
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.caption2.bold())
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            
            let days = generateDaysInMonth(for: selectedDate)
            let columns = Array(repeating: GridItem(.flexible()), count: 7)
            
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(days, id: \.self) { date in
                    if let date = date {
                        VStack(spacing: 4) {
                            Text("\(calendar.component(.day, from: date))")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(isSameDay(date, selectedDate) ? .white : .white.opacity(0.9))
                                .frame(width: 35, height: 35)
                                .background(
                                    Circle()
                                        .fill(isSameDay(date, selectedDate) ? Color.blue : Color.clear)
                                )
                            
                            // Der rote Punkt unter dem Datum
                            if hasAttack(on: date) {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 4, height: 4)
                            } else {
                                Circle()
                                    .fill(Color.clear)
                                    .frame(width: 4, height: 4)
                            }
                        }
                        .onTapGesture {
                            selectedDate = date
                        }
                    } else {
                        Color.clear.frame(width: 35, height: 35)
                    }
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 25).fill(Color.white.opacity(0.05)))
    }
    
    func hasAttack(on date: Date) -> Bool {
        entries.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        calendar.isDate(date1, inSameDayAs: date2)
    }
    
    func changeMonth(by value: Int) {
        if let newDate = calendar.date(byAdding: .month, value: value, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    func generateDaysInMonth(for date: Date) -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: date),
              let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) else { return [] }
        
        let weekday = calendar.component(.weekday, from: firstOfMonth)
        // Anpassung für deutschen Wochenstart (Montag)
        let offset = (weekday + 5) % 7
        
        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in 1...range.count {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(date)
            }
        }
        return days
    }
}

// 2. DIE HAUPTVIEW (KalenderAuswertung)
struct KalenderAuswertung: View {
    // GEÄNDERT: Nutzt das globale EnvironmentObject
    @EnvironmentObject var manager: DiaryManager
    @State private var selectedDate = Date()
    
    func entries(for date: Date) -> [DiaryEntry] {
        manager.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.05, blue: 0.12).ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    
                    // Header
                    HStack {
                        Text("Kalender")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)

                    // Kalender Komponente
                    CleanCalendarView(selectedDate: $selectedDate, entries: manager.entries)
                        .padding(.horizontal)

                    // INFO BOX für den gewählten Tag
                    let tagesEintraege = entries(for: selectedDate)
                    VStack(alignment: .leading, spacing: 12) {
                        Text(selectedDate.formatted(Date.FormatStyle().day().month(.wide).year().locale(Locale(identifier: "de_DE"))))
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        if tagesEintraege.isEmpty {
                            Text("Keine Einträge für diesen Tag.")
                                .foregroundColor(.white.opacity(0.4))
                        } else {
                            HStack {
                                Circle().fill(.red).frame(width: 10, height: 10)
                                Text("\(tagesEintraege.count) Panikattacke\(tagesEintraege.count > 1 ? "n" : "")")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            let avgStress = tagesEintraege.reduce(0){$0 + $1.stressLevel} / Double(tagesEintraege.count)
                            Text("Durchschn. Stress: \(String(format: "%.1f", avgStress))")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.08)))
                    .padding(.horizontal)

                    // MONATSÜBERSICHT CHART
                    VStack(alignment: .leading, spacing: 15) {
                        Text("STRESSVERLAUF")
                            .font(.caption.bold())
                            .foregroundColor(.gray)
                            .padding(.leading, 10)
                        
                        let calendar = Calendar.current
                        let range = calendar.range(of: .day, in: .month, for: selectedDate)!
                        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate))!
                        
                        let monthlyEntries = manager.entries.filter {
                            calendar.isDate($0.date, equalTo: selectedDate, toGranularity: .month)
                        }
                        
                        let grouped = Dictionary(grouping: monthlyEntries) {
                            calendar.startOfDay(for: $0.date)
                        }
                        
                        let dailyData: [(date: Date, stress: Double)] = range.compactMap { day in
                            guard let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) else { return nil }
                            let stress = grouped[date]?.map { $0.stressLevel }.max() ?? 0
                            return (date, stress)
                        }
                        
                        Chart {
                            ForEach(dailyData, id: \.date) { item in
                                LineMark(
                                    x: .value("Tag", item.date, unit: .day),
                                    y: .value("Stress", item.stress)
                                )
                                .foregroundStyle(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                                .interpolationMethod(.catmullRom)
                                
                                if item.stress > 0 {
                                    PointMark(
                                        x: .value("Tag", item.date, unit: .day),
                                        y: .value("Stress", item.stress)
                                    )
                                    .foregroundStyle(.red)
                                    .symbolSize(40)
                                }
                            }
                        }
                        .frame(height: 180)
                        .chartYScale(domain: 0...10)
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day, count: 5)) {
                                AxisValueLabel(format: .dateTime.day())
                                    .foregroundStyle(.gray.opacity(0.4))
                            }
                        }
                    }
                    .padding(25)
                    .background(RoundedRectangle(cornerRadius: 25).fill(Color.white.opacity(0.05)))
                    .padding(.horizontal)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

#Preview {
    KalenderAuswertung()
        .environmentObject(DiaryManager())
}

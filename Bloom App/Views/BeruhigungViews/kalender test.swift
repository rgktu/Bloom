import SwiftUI
import Charts

// 1. Das Modell (Datenstruktur)
struct PanikPunkt: Identifiable {
    let id = UUID()
    let datum: Date
    let stress: Double
    let hatPanik: Bool
}

struct KalenderAuswertung: View {
    @State private var selectedDate = Date()
    @State private var animateGradient = false
    
    // 2. Daten-Generator für 30 Tage
    let monatsDaten: [PanikPunkt] = (0..<30).map { i in
        PanikPunkt(
            datum: Calendar.current.date(byAdding: .day, value: -i, to: Date())!,
            stress: Double.random(in: 1...9),
            hatPanik: i % 7 == 0
        )
    }.reversed()

    var body: some View {
        ZStack {
            // --- DESIGN: ANIMIERTER HINTERGRUND ---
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
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 25) {
                    
                    // --- ÜBERSCHRIFT ---
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Verlauf")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                            .kerning(1.2)
                        Text("Kalender")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 25)
                    .padding(.top, 20)

                    // 2. WEISSER KALENDER
                    DatePicker("Datum", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(GraphicalDatePickerStyle())
                        .accentColor(.blue)
                        .padding(15)
                        .background(RoundedRectangle(cornerRadius: 25).fill(Color.white.opacity(0.95)))
                        .padding(.horizontal)

                    // --- 3. DYNAMISCHE TAGESANZEIGE & EINTREGE ---
                    VStack(alignment: .leading, spacing: 15) {
                        let dailyData = monatsDaten.filter { Calendar.current.isDate($0.datum, inSameDayAs: selectedDate) }
                        
                        Text(selectedDate.formatted(.dateTime.day().month(.wide).year()))
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)

                        if dailyData.isEmpty {
                            // HALBMOND FALLBACK
                            HStack(spacing: 15) {
                                Image(systemName: "moon.stars.fill")
                                    .font(.title2)
                                    .foregroundColor(.cyan.opacity(0.6))
                                Text("Keine Einträge vorhanden")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 30)
                            .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.03)))
                        } else {
                            // Wenn Daten da sind, zeigen wir hier z.B. eine Kurzzusammenfassung
                            ForEach(dailyData) { punkt in
                                HStack {
                                    Text("Stresslevel:")
                                        .foregroundColor(.white.opacity(0.7))
                                    Text("\(Int(punkt.stress))")
                                        .bold()
                                        .foregroundColor(.cyan)
                                    Spacer()
                                    if punkt.hatPanik {
                                        Text("⚠️ Panik")
                                            .font(.caption.bold())
                                            .foregroundColor(.red)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Capsule().fill(Color.red.opacity(0.2)))
                                    }
                                }
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.08)))
                            }
                        }
                    }
                    .padding(.horizontal)

                    // 4. DAS BOGEN-DIAGRAMM
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Monatsübersicht")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Chart {
                            ForEach(monatsDaten) { punkt in
                                AreaMark(
                                    x: .value("Tag", punkt.datum, unit: .day),
                                    y: .value("Stress", punkt.stress)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(LinearGradient(colors: [.blue.opacity(0.4), .clear], startPoint: .top, endPoint: .bottom))

                                LineMark(
                                    x: .value("Tag", punkt.datum, unit: .day),
                                    y: .value("Stress", punkt.stress)
                                )
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: 3))
                                .foregroundStyle(.cyan)

                                if punkt.hatPanik {
                                    PointMark(
                                        x: .value("Tag", punkt.datum, unit: .day),
                                        y: .value("Stress", punkt.stress)
                                    )
                                    .foregroundStyle(.red)
                                    .symbolSize(60)
                                }
                            }
                        }
                        .frame(height: 150)
                        .chartYScale(domain: 0...10)
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day, count: 7)) {
                                AxisValueLabel(format: .dateTime.day().month()).foregroundStyle(.white.opacity(0.5))
                            }
                        }
                    }
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 25).fill(Color.white.opacity(0.05)))
                    .padding(.horizontal)

                    // INFOTEXT
                    HStack {
                        Circle().fill(.red).frame(width: 8, height: 8)
                        Text("Rote Punkte markieren kritische Momente")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }
            }
        }
    }
}

#Preview {
    KalenderAuswertung()
}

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
            // Dunkler Hintergrund für den "Vibe"
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    
                    DatePicker("Datum", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(GraphicalDatePickerStyle())
                        .padding(15)
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.9)))
                        .padding(.horizontal)

                    // DAS BOGEN-DIAGRAMM MIT FÜLLUNG
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Stress & Panik Verlauf")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Chart {
                            ForEach(monatsDaten) { punkt in
                                // A. Die Füllung unter dem Bogen
                                AreaMark(
                                    x: .value("Tag", punkt.datum, unit: .day),
                                    y: .value("Stress", punkt.stress)
                                )
                                .interpolationMethod(.catmullRom) // Macht es kurvig
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.5), .blue.opacity(0.0)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )

                                // B. Die Haupt-Linie (Bogen)
                                LineMark(
                                    x: .value("Tag", punkt.datum, unit: .day),
                                    y: .value("Stress", punkt.stress)
                                )
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: 3))
                                .foregroundStyle(.cyan)

                                // C. Rote Marker für Panik-Tage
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
                        .frame(height: 200)
                        .chartYScale(domain: 0...10)
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day, count: 7)) {
                                AxisValueLabel(format: .dateTime.day().month())
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                        }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05)))
                    .padding(.horizontal)

                    // INFOTEXT
                    HStack {
                        Circle().fill(.red).frame(width: 10, height: 10)
                        Text("Punkte markieren Panikattacken")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                    }
                    .padding(.horizontal, 30)
                }
            }
        }
    }
}

// Vorschau-Code
#Preview {
    KalenderAuswertung()
}

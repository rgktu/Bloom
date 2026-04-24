//
//  Daten für Auswerung.swift
//  Bloom App
//
//  Created by ta634 on 02.03.26.
//
import SwiftUI
import Charts

struct PanikDaten: Identifiable {
    let id = UUID()
    let datum: Date
    let stressLevel: Double
    let symptom: String
    let hatPanik: Bool
}

func generiereMonatsDaten() -> [PanikDaten] {
    var daten: [PanikDaten] = []
    let calendar = Calendar.current
    
    for i in 0..<30 {
        if let checkDatum = calendar.date(byAdding: .day, value: -i, to: Date()) {
            let neuerEintrag = PanikDaten(
                datum: checkDatum,
                stressLevel: Double.random(in: 1...10),
                symptom: i % 5 == 0 ? "Herzrasen" : "Ruhig",
                hatPanik: i % 5 == 0
            )
            daten.append(neuerEintrag)
        }
    }
    return daten
}

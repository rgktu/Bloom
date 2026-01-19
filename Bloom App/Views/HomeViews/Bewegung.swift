//
//  Bewegung.swift
//  Bloom App
//
//  Created by Göktu on 18.01.26.
//

import SwiftUI

struct Bewegung: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Hintergrund passend zum Homescreen-Stil
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // MARK: - Header
                    HStack(alignment: .top) {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.7))
                                .padding(12)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Bewegung")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            Text("Sanfte Beruhigungsübungen")
                                .font(.subheadline)
                                .foregroundColor(.blue.opacity(0.6))
                        }
                        .padding(.leading, 8)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // MARK: - Empfohlene Übung (Highlight Card)
                    VStack(spacing: 20) {
                        HStack {
                            Text("EMPFOHLEN")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.4))
                                .cornerRadius(8)
                            Spacer()
                        }
                        
                        Image(systemName: "figure.walk.circle.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                            .foregroundColor(Color(red: 65/255, green: 130/255, blue: 240/255))
                        
                        Text("Progressive\nMuskelentspannung")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Button(action: { }) {
                            Text("Starten")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(red: 30/255, green: 60/255, blue: 150/255))
                                .cornerRadius(15)
                        }
                    }
                    .padding(25)
                    .background(RoundedRectangle(cornerRadius: 35).fill(Color.white.opacity(0.05)))
                    .overlay(RoundedRectangle(cornerRadius: 35).stroke(Color.white.opacity(0.1), lineWidth: 1))
                    .padding(.horizontal)
                    
                    // MARK: - Liste aller Übungen
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Alle Übungen")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        ExerciseRow(icon: "figure.yoga", title: "Sanftes Dehnen", subtitle: "4 Min • Sehr ruhig")
                        ExerciseRow(icon: "figure.yoga", title: "Yoga Fokus", subtitle: "8 Min • Entspannend")
                        ExerciseRow(icon: "figure.yoga", title: "Qi Gong Basis", subtitle: "5 Min • Fließend")
                    }
                }
                .padding(.bottom, 120)
            }
        }
    }
}

// MARK: - Subview: Exercise Row (1zu1 wie auf dem Bild)
struct ExerciseRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    // Die Farben basierend auf deinem Screenshot
    let darkBlueBg = Color(red: 25/255, green: 35/255, blue: 65/255)
    let playButtonBlue = Color(red: 45/255, green: 70/255, blue: 145/255)
    
    var body: some View {
        HStack(spacing: 15) {
            // Linkes Icon-Quadrat mit blauem Hintergrund
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(darkBlueBg)
                    .frame(width: 54, height: 54)
                
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.white)
            }
            
            // Text-Bereich
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            // Rechter Play-Button (Kreis mit Dreieck)
            ZStack {
                Circle()
                    .fill(playButtonBlue)
                    .frame(width: 36, height: 36)
                
                Image(systemName: "play.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.white)
                    .offset(x: 1) // Optische Korrektur für das Dreieck
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color.white.opacity(0.03)) // Sehr dezente Zeilen-Hintergrund
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

struct Bewegung_Previews: PreviewProvider {
    static var previews: some View {
        Bewegung().preferredColorScheme(.dark)
    }
}

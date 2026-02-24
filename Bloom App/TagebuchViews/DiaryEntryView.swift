//
//  DiaryEntryView.swift
//  Bloom App
//
//  Created by TA613 on 16.02.26.
//

import SwiftUI

struct DiaryEntryView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentStep = 1
    
    var body: some View {
        ZStack {
            // Dunkler Hintergrund (passend zum Homescreen)
            Color(red: 8/255, green: 12/255, blue: 23/255).ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header mit Progress Bar
                headerView
                
                if currentStep == 1 {
                    MoodSelectionStep(onNext: { currentStep = 2 })
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                } else {
                    // Platzhalter für den nächsten Schritt (Location)
                    VStack {
                        Text("Wo bist du?")
                            .font(.largeTitle)
                            .foregroundColor(.white)
                        Button("Zurück") { withAnimation { currentStep = 1 } }
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationBarHidden(true)
    }
    
    private var headerView: some View {
        VStack(spacing: 20) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Circle().fill(Color.white.opacity(0.1)))
                }
                Spacer()
                Text("Blühtagebuch")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                // Unsichtbarer Button für das Layout-Gleichgewicht
                Color.clear.frame(width: 40)
            }
            
            // Progress Bar
            HStack(spacing: 6) {
                ForEach(0..<4) { index in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(index < currentStep ? Color.blue : Color.white.opacity(0.1))
                        .frame(height: 6)
                }
            }
        }
    }
}

// MARK: - Schritt 1: Stimmungsauswahl (Glow Design)
struct MoodSelectionStep: View {
    var onNext: () -> Void
    
    var body: some View {
        VStack(spacing: 40) {
            Text("Wie fühlst du dich gerade?")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.top, 20)
            
            // Das Grid für die Glow-Bubbles (genau wie im Bild)
            VStack(spacing: 30) {
                HStack(spacing: 25) {
                    MoodBubble(icon: "face.smiling", title: "Fröhlich", color: Color.yellow, glowColor: .yellow)
                    MoodBubble(icon: "favorite", title: "Geliebt", color: Color.purple, glowColor: .purple)
                }
                
                HStack(spacing: 25) {
                    MoodBubble(icon: "cloud.fill", title: "Nachdenklich", color: Color.blue, glowColor: .blue)
                    MoodBubble(icon: "bolt.fill", title: "Energisch", color: Color.pink, glowColor: .pink)
                }
            }
            
            Spacer()
            
            Button(action: { withAnimation { onNext() } }) {
                Text("Weiter")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(20)
                    .shadow(color: .blue.opacity(0.4), radius: 10)
            }
        }
    }
}

// MARK: - Die leuchtende Bubble Komponente
struct MoodBubble: View {
    let icon: String
    let title: String
    let color: Color
    let glowColor: Color
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Der Glow-Effekt im Hintergrund
                Circle()
                    .fill(glowColor.opacity(0.3))
                    .frame(width: 100, height: 100)
                    .blur(radius: 15)
                
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 90, height: 90)
                    .overlay(Circle().stroke(glowColor.opacity(0.5), lineWidth: 2))
                
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold))
                .tracking(2)
                .foregroundColor(glowColor.opacity(0.8))
        }
    }
}

#Preview {
    DiaryEntryView()
}

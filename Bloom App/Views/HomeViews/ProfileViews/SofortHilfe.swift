//
//  SofortHilfe.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//


import SwiftUI

struct SofortHilfe: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Hintergrund-Farbe passend zum Bloom-Design
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                // Icon Bereich
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                // Titel
                Text("Sofort-Hilfe")
                    .font(.title.bold())
                    .foregroundColor(.white)
                
                // Content Bereich
                VStack(spacing: 15) {
                    Text("In Bearbeitung")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Hier findest du bald schnelle Hilfe-Optionen und Sofort-Maßnahmen für akute Momente.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 30)
                }
                
                // Professioneller Lade-Indikator
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.2)
                    .padding(.top, 10)
                
                Spacer()
            }
            .padding(.top, 50)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                }
            }
        }
    }
}

#Preview {
    SofortHilfe()
}

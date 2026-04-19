
//
//  EmailVerificationView.swift
//  Bloom App
//
//  Created by TA611 on 18.01.26.
// Am 14.04.2026 von Joshua Verändert

import SwiftUI

struct EmailVerificationView: View {
    @Binding var path: NavigationPath
    let email: String
    
    var body: some View {
        ZStack {
            Color(red: 13/255, green: 22/255, blue: 38/255).ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Illustration oder Icon
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 150, height: 150)
                    
                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                }
                .padding(.top, 40)
                
                VStack(spacing: 12) {
                    Text("E-Mail bestätigen")
                        .font(.largeTitle).bold()
                        .foregroundColor(.white)
                    
                    Text("Wir haben einen Bestätigungslink an\n**\(email)** gesendet.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                        .lineSpacing(4)
                }
                
                Spacer()
                
                // Button um zum Login zu gehen
                Button(action: {
                    path = NavigationPath() // Zurück zum Start
                }) {
                    Text("Zum Login")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.blue)
                        .cornerRadius(28)
                }
                
                Button(action: {
                    // Logik für "E-Mail erneut senden"
                }) {
                    Text("E-Mail nicht erhalten? Erneut senden")
                        .font(.footnote)
                        .foregroundColor(.blue)
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 25)
        }
        .navigationBarHidden(true)
    }
}
#Preview {
    EmailVerificationView(
        path: .constant(NavigationPath()),
        email: "test@example.com"
    )
}

//
//  ResetPasswordView.swift
//  Bloom App
//
//  Created by Göktu on 17.01.26.
// Am 14.04.2026 von Joshua Verändert

import SwiftUI

struct ResetPasswordView: View {
    // WICHTIG: Erwartet jetzt den Pfad
    @Binding var path: NavigationPath
    
    @State private var newPass = ""
    @State private var confirmPass = ""
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 13/255, green: 22/255, blue: 38/255).ignoresSafeArea()
            
            VStack(spacing: 25) {
                // Header mit Zurück-Button
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                    Circle().frame(width: 44).opacity(0)
                }
                .padding(.horizontal)
                
                Text("Passwort ändern")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
                VStack(spacing: 15) {
                    BloomInputField(label: "NEUES PASSWORT", placeholder: "********", text: $newPass, isSecure: true)
                    BloomInputField(label: "BESTÄTIGEN", placeholder: "********", text: $confirmPass, isSecure: true)
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Speicher-Button: Schließt alles und geht zurück zum Start
                Button(action: {
                    // Hier Passwort-Logik einfügen
                    path = NavigationPath() // Setzt alles zurück auf Anfang
                }) {
                    Text("Speichern")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(newPass.isEmpty || newPass != confirmPass ? Color.gray.opacity(0.4) : Color.blue)
                        .cornerRadius(28)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                .disabled(newPass.isEmpty || newPass != confirmPass)
            }
        }
        .navigationBarHidden(true)
    }
}

// Preview für Xcode
#Preview {
    ResetPasswordView(path: .constant(NavigationPath()))
}

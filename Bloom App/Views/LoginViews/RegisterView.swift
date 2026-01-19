//
//  RegisterView.swift
//  Bloom App
//
//  Created by Göktu on 18.01.26.
//

import SwiftUI

struct RegisterView: View {
    @State private var name = ""
    @State private var email = ""
    @State private var pass = ""
    @State private var confirm = ""
    @State private var agb = false
    
    @Binding var path: NavigationPath
    
    var isFormValid: Bool {
        let hasAtSymbol = email.contains("@")
        let passwordsMatch = !pass.isEmpty && pass == confirm
        let nameNotEmpty = !name.isEmpty
        return agb && hasAtSymbol && passwordsMatch && nameNotEmpty
    }
    
    var body: some View {
        ZStack {
            // Bloom Hintergrund
            Color(red: 13/255, green: 22/255, blue: 38/255)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    // DER PFEIL OBEN LINKS
                    Button(action: {
                        // Leert den gesamten Pfad und schickt dich sofort
                        // zur allerersten Seite (ContentView/Startseite)
                        path = NavigationPath()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding([.horizontal, .top])
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 25) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Account erstellen")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                            Text("Beginne deine Reise mit Bloom.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.top, 20)
                        
                        // Input Fields
                        VStack(spacing: 18) {
                            BloomInputField(label: "VORNAME", placeholder: "Wie heißt du?", text: $name)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                BloomInputField(label: "E-MAIL", placeholder: "mail@beispiel.de", text: $email)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                
                                if !email.isEmpty && !email.contains("@") {
                                    Text("Ungültige E-Mail Adresse")
                                        .font(.caption2)
                                        .foregroundColor(.red.opacity(0.8))
                                        .padding(.leading, 5)
                                }
                            }
                            
                            BloomInputField(label: "PASSWORT", placeholder: "********", text: $pass, isSecure: true)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                BloomInputField(label: "WIEDERHOLEN", placeholder: "********", text: $confirm, isSecure: true)
                                if !confirm.isEmpty && pass != confirm {
                                    Text("Passwörter stimmen nicht überein")
                                        .font(.caption2)
                                        .foregroundColor(.red.opacity(0.8))
                                        .padding(.leading, 5)
                                }
                            }
                        }
                        
                        Toggle(isOn: $agb) {
                            Text("Ich akzeptiere die AGB & Datenschutzbestimmungen")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .toggleStyle(CheckboxStyle())
                    }
                    .padding(.horizontal, 25)
                }
                
                // Buttons unten
                VStack(spacing: 16) {
                    Button(action: {
                        // Nach Erstellung ebenfalls zur Startseite
                        path = NavigationPath()
                    }) {
                        Text("Konto erstellen")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(isFormValid ? Color.blue : Color.white.opacity(0.1))
                            .cornerRadius(28)
                    }
                    .disabled(!isFormValid)
                    
                    HStack(spacing: 4) {
                        Text("Bereits ein Konto?")
                            .foregroundColor(.white.opacity(0.6))
                        
                        // DIREKTER SPRUNG IN DIE LOGIN VIEW
                        Button(action: {
                            path.append("login")
                        }) {
                            Text("Anmelden")
                                .foregroundColor(.blue)
                                .bold()
                        }
                    }
                    .font(.system(size: 15))
                }
                .padding(.horizontal, 25)
                .padding(.bottom, 20)
                .background(Color(red: 13/255, green: 22/255, blue: 38/255))
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(for: String.self) { value in
            if value == "login" {
                LoginView(path: $path)
            }
        }
    }
}

#Preview {
    RegisterView(path: .constant(NavigationPath()))
}

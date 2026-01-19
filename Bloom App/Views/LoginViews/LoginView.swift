//
//  LoginView.swift
//  Bloom App
//
//  Created by Göktu on 17.01.26.
//

import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @Environment(\.dismiss) var dismiss
    
    // Verbindung zum Navigationspfad
    @Binding var path: NavigationPath
    
    // Logik-Check für den Login-Button
    var isLoginValid: Bool {
        // Email muss ein @ enthalten und Passwort darf nicht leer sein
        email.contains("@") && !password.isEmpty
    }
    
    var body: some View {
        ZStack {
            Color(red: 13/255, green: 22/255, blue: 38/255)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                // Header
                HStack {
                    Button(action: {
                        // Reset: Zurück zur ContentView
                        path = NavigationPath()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("Anmelden")
                        .foregroundColor(.white)
                        .bold()
                    Spacer()
                    // Unsichtbarer Platzhalter für die Symmetrie
                    Circle().frame(width: 44).opacity(0)
                }
                .padding(.horizontal)
                
                // Begrüßung
                VStack(alignment: .leading, spacing: 8) {
                    Text("Willkommen zurück")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                    Text("Schön, dass du wieder da bist.")
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                // Eingabefelder
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        BloomInputField(label: "E-MAIL", placeholder: "mail@beispiel.de", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        
                        // Kleiner Hinweis bei fehlendem @
                        if !email.isEmpty && !email.contains("@") {
                            Text("Ungültige E-Mail Adresse")
                                .font(.caption2)
                                .foregroundColor(.red.opacity(0.8))
                                .padding(.leading, 5)
                        }
                    }
                    
                    VStack(alignment: .trailing, spacing: 10) {
                        BloomInputField(label: "PASSWORT", placeholder: "********", text: $password, isSecure: true)
                        
                        NavigationLink(destination: ForgotPasswordView(path: $path)) {
                            Text("Passwort vergessen?")
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Login Button
                Button(action: {
                    // Login Logik hier ausführen
                    print("Login versucht mit: \(email)")
                    
                    // NAVIGATIONS-LOGIK: Schiebt den Homescreen auf den Stack
                    path.append("home")
                }) {
                    Text("Anmelden")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        // Blau wenn valide, sonst dezent dunkel
                        .background(isLoginValid ? Color.blue : Color.white.opacity(0.1))
                        .cornerRadius(28)
                }
                .padding(.horizontal)
                .disabled(!isLoginValid) // Button deaktivieren wenn nicht valide
                
                // Footer mit Slide-Effekt
                HStack(spacing: 4) {
                    Text("Noch kein Account?")
                        .foregroundColor(.gray)
                    
                    Button(action: {
                        // Append erzeugt den Slide-Effekt nach rechts zur RegisterView
                        path.append("register")
                    }) {
                        Text("Registrieren")
                            .foregroundColor(.blue)
                            .bold()
                    }
                }
                .font(.system(size: 15))
                .padding(.bottom, 20)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    LoginView(path: .constant(NavigationPath()))
}

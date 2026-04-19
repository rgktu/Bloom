//
//  ForgotPasswordView.swift
//  Bloom App
//
//  Created by Göktu on 18.01.26.
// Am 14.04.2026 von Joshua Verändert

import SwiftUI
import FirebaseAuth

struct ForgotPasswordView: View {
    @Binding var path: NavigationPath
    @Environment(\.dismiss) var dismiss
    
    @State private var email = ""
    @State private var errorMessage = ""
    @State private var showSuccess = false
    @State private var isLoading = false
    
    var body: some View {
        ZStack {
            Color(red: 13/255, green: 22/255, blue: 38/255).ignoresSafeArea()
            
            VStack(spacing: 25) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Vergessen?")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                    
                    Text("Gib deine E-Mail an. Wir senden dir einen Link, mit dem du dein Passwort sofort zurücksetzen kannst.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                // Eingabebereich
                VStack(alignment: .leading, spacing: 20) {
                    BloomInputField(label: "E-MAIL", placeholder: "Deine registrierte Mail", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.leading, 5)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Aktions-Button
                Button(action: {
                    sendResetLink()
                }) {
                    HStack {
                        if isLoading {
                            ProgressView().tint(.white).padding(.trailing, 5)
                        }
                        Text("Link senden")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(email.contains("@") ? Color.blue : Color.white.opacity(0.1))
                    .cornerRadius(28)
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
                .disabled(!email.contains("@") || isLoading)
            }
            
            // Erfolgsoverlay
            if showSuccess {
                Color.black.opacity(0.9).ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    Text("E-Mail versendet!")
                        .font(.title2).bold()
                        .foregroundColor(.white)
                    Text("Check dein Postfach (auch Spam).")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button("Zurück zum Login") {
                        path = NavigationPath()
                    }
                    .foregroundColor(.blue)
                    .padding(.top, 20)
                }
                .transition(.move(edge: .bottom))
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Firebase Logik
    func sendResetLink() {
        errorMessage = ""
        isLoading = true
        
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            isLoading = false
            if let error = error {
                let nsError = error as NSError
                switch nsError.code {
                case AuthErrorCode.userNotFound.rawValue:
                    errorMessage = "Diese E-Mail ist uns nicht bekannt."
                case AuthErrorCode.invalidEmail.rawValue:
                    errorMessage = "Bitte gib eine gültige E-Mail ein."
                default:
                    errorMessage = "Fehler: \(error.localizedDescription)"
                }
            } else {
                withAnimation {
                    showSuccess = true
                }
            }
        }
    }
}
#Preview {
    ForgotPasswordView(
        path: .constant(NavigationPath())
    )
}

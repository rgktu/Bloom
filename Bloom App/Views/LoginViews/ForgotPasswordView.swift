//
//  ForgotPasswordView.swift
//  Bloom App
//
//  Created by Göktu on 18.01.26.
//

import SwiftUI

enum ResetStep {
    case email, code, reset
}

struct ForgotPasswordView: View {
    @Binding var path: NavigationPath
    @Environment(\.dismiss) var dismiss
    
    // Status-Variablen
    @State private var currentStep: ResetStep = .email
    @State private var email = ""
    @State private var verificationCode = ""
    @State private var newPass = ""
    @State private var confirmPass = ""
    @State private var showSuccess = false
    
    var body: some View {
        ZStack {
            Color(red: 13/255, green: 22/255, blue: 38/255).ignoresSafeArea()
            
            VStack(spacing: 25) {
                // Header
                HStack {
                    Button(action: {
                        if currentStep == .email { dismiss() }
                        else if currentStep == .code { withAnimation { currentStep = .email } }
                        else { withAnimation { currentStep = .code } }
                    }) {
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
                    Text(titleForStep())
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                    
                    Text(subtitleForStep())
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                // Content Bereich wechselt je nach Step
                VStack(spacing: 20) {
                    if currentStep == .email {
                        VStack(alignment: .leading, spacing: 4) {
                            BloomInputField(label: "E-MAIL", placeholder: "Deine registrierte Mail", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                            
                            if !email.isEmpty && !email.contains("@") {
                                Text("Ungültige E-Mail Adresse")
                                    .font(.caption2)
                                    .foregroundColor(.red.opacity(0.8))
                                    .padding(.leading, 5)
                            }
                        }
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                        
                    } else if currentStep == .code {
                        VStack(alignment: .leading, spacing: 4) {
                            BloomInputField(label: "VERIFIZIERUNGSCODE", placeholder: "6-stelliger Code", text: $verificationCode)
                                .keyboardType(.numberPad)
                            
                            if !verificationCode.isEmpty && verificationCode.count < 4 {
                                Text("Code ist zu kurz")
                                    .font(.caption2)
                                    .foregroundColor(.red.opacity(0.8))
                                    .padding(.leading, 5)
                            }
                        }
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                        
                    } else {
                        VStack(spacing: 18) {
                            BloomInputField(label: "NEUES PASSWORT", placeholder: "********", text: $newPass, isSecure: true)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                BloomInputField(label: "BESTÄTIGEN", placeholder: "********", text: $confirmPass, isSecure: true)
                                
                                if !confirmPass.isEmpty && newPass != confirmPass {
                                    Text("Passwörter stimmen nicht überein")
                                        .font(.caption2)
                                        .foregroundColor(.red.opacity(0.8))
                                        .padding(.leading, 5)
                                }
                            }
                        }
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Aktions-Button
                Button(action: {
                    handleButtonClick()
                }) {
                    Text(buttonTitleForStep())
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(isButtonDisabled() ? Color.white.opacity(0.1) : Color.blue)
                        .cornerRadius(28)
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
                .disabled(isButtonDisabled())
            }
            
            // Erfolgsoverlay
            if showSuccess {
                Color.black.opacity(0.9).ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                    Text("Passwort geändert!")
                        .font(.title2).bold()
                        .foregroundColor(.white)
                    Text("Du kannst dich jetzt einloggen.")
                        .foregroundColor(.gray)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Hilfsfunktionen
    
    func titleForStep() -> String {
        switch currentStep {
        case .email: return "Vergessen?"
        case .code: return "Code eingeben"
        case .reset: return "Neues Passwort"
        }
    }
    
    func subtitleForStep() -> String {
        switch currentStep {
        case .email: return "Gib deine E-Mail an, um einen Code zu erhalten."
        case .code: return "Wir haben dir einen Code an \(email) gesendet."
        case .reset: return "Wähle ein starkes Passwort für deinen Account."
        }
    }
    
    func buttonTitleForStep() -> String {
        switch currentStep {
        case .email: return "Code senden"
        case .code: return "Code bestätigen"
        case .reset: return "Passwort speichern"
        }
    }
    
    func isButtonDisabled() -> Bool {
        switch currentStep {
        case .email: return email.isEmpty || !email.contains("@")
        case .code: return verificationCode.count < 4
        case .reset: return newPass.isEmpty || newPass != confirmPass
        }
    }
    
    func handleButtonClick() {
        withAnimation(.spring()) {
            switch currentStep {
            case .email:
                currentStep = .code
            case .code:
                currentStep = .reset
            case .reset:
                saveAndExit()
            }
        }
    }
    
    func saveAndExit() {
        withAnimation { showSuccess = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            path = NavigationPath()
        }
    }
}

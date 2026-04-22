import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct KontaktView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var settings: UserSettings
    
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var message: String = ""
    @State private var isSending = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    // MARK: - Akzent-Design
    private let accentGradient = LinearGradient(
        gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.4)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        ZStack {
            // Hintergrund-Farbe
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            // Subtiler Glow-Effekt im Hintergrund
            VStack {
                Circle()
                    .fill(Color.blue.opacity(0.12))
                    .frame(width: 350)
                    .blur(radius: 70)
                    .offset(x: -120, y: -100)
                Spacer()
            }
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // Header mit Back-Button
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Circle().fill(Color.white.opacity(0.08)))
                        }
                        Spacer()
                    }
                    .padding(.top, 20)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Kontaktiere uns")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Hast du Fragen, Feedback oder Probleme mit der App? Schreib uns eine Nachricht.")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                            .lineSpacing(4)
                    }
                    
                    VStack(spacing: 20) {
                        // Eingabefelder
                        contactField(label: "Name", text: $name, placeholder: "Dein Name")
                        
                        contactField(label: "E-Mail", text: $email, placeholder: "Deine E-Mail Adresse")
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                        
                        // NACHRICHTEN FELD (VOLL TRANSPARENT)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Nachricht")
                                .font(.caption).fontWeight(.bold)
                                .foregroundColor(.white.opacity(0.5))
                            
                            ZStack(alignment: .topLeading) {
                                // Rahmen & Hintergrund
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.03))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(accentGradient, lineWidth: 1.5)
                                    )
                                
                                // Der Editor selbst
                                TextEditor(text: $message)
                                    .scrollContentBackground(.hidden) // Entfernt das Weiß
                                    .background(Color.clear)          // Macht es transparent
                                    .foregroundColor(.white)
                                    .padding(10)
                                
                                // Platzhalter Text
                                if message.isEmpty {
                                    Text("Wie können wir dir helfen?")
                                        .foregroundColor(.white.opacity(0.2))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 18)
                                        .allowsHitTesting(false)
                                }
                            }
                            .frame(height: 180)
                        }
                    }
                    .padding(.top, 10)
                    
                    // Senden Button
                    Button(action: sendMessage) {
                        HStack(spacing: 12) {
                            if isSending {
                                ProgressView().tint(.white)
                            } else {
                                Text("Nachricht senden")
                                    .fontWeight(.bold)
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 16))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(message.isEmpty || name.isEmpty || email.isEmpty ? Color.white.opacity(0.1) : Color.blue)
                                .shadow(color: (message.isEmpty || name.isEmpty || email.isEmpty ? Color.clear : Color.blue.opacity(0.3)), radius: 10, y: 5)
                        )
                        .foregroundColor(message.isEmpty || name.isEmpty || email.isEmpty ? .white.opacity(0.3) : .white)
                    }
                    .disabled(isSending || message.isEmpty || name.isEmpty || email.isEmpty)
                    .padding(.top, 20)
                    .padding(.bottom, 50)
                }
                .padding(.horizontal, 25)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            if !settings.isGuest {
                self.name = settings.name
                self.email = settings.email
            }
        }
        .alert("Kontakt", isPresented: $showAlert) {
            Button("OK") { if alertMessage.contains("gesendet") { dismiss() } }
        } message: {
            Text(alertMessage)
        }
    }
    
    // Hilfskomponente für die Textfelder
    private func contactField(label: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption).fontWeight(.bold)
                .foregroundColor(.white.opacity(0.5))
            
            TextField("", text: text, prompt: Text(placeholder).foregroundColor(.white.opacity(0.2)))
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.03))
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(accentGradient, lineWidth: 1.5)
                    }
                )
                .foregroundColor(.white)
                .tint(.blue)
        }
    }
    
    // Firebase Logik
    private func sendMessage() {
        isSending = true
        let db = Firestore.firestore()
        
        let messageData: [String: Any] = [
            "senderName": name,
            "senderEmail": email,
            "message": message,
            "timestamp": FieldValue.serverTimestamp(),
            "userID": Auth.auth().currentUser?.uid ?? "Guest",
            "status": "new"
        ]
        
        db.collection("support_tickets").addDocument(data: messageData) { error in
            isSending = false
            if let error = error {
                alertMessage = "Fehler: \(error.localizedDescription)"
            } else {
                alertMessage = "Deine Nachricht wurde gesendet! Wir melden uns bald bei dir."
            }
            showAlert = true
        }
    }
}

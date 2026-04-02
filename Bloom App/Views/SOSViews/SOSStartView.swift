//
//  SOSStartView.swift
//  Bloom App
//

import SwiftUI

struct SOSStartView: View {
    @Binding var isPresented: Bool
    @Binding var selectedTab: String
    @State private var animateCircles = false
    
    // 1. Zugriff auf die gespeicherten Notfallkontakte
    @AppStorage("emergency_contacts") private var contactsData: Data = Data()
    
    var body: some View {
        ZStack {
            // Hintergrund (Dunkelblau wie in deiner App)
            Color(red: 10/255, green: 17/255, blue: 33/255)
                .ignoresSafeArea()
            
            // MARK: - Header & Schließen
            VStack {
                HStack {
                    Spacer()
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white.opacity(0.15))
                    }
                    .padding(25)
                }
                Spacer()
            }
            
            VStack(spacing: 0) {
                // Titel
                Text("Hilfe rufen")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                
                Spacer()
                
                // MARK: - SOS Buttons Bereich
                VStack(spacing: 50) {
                    
                    // 1. Nachricht mit Standort (Blau pulsierend)
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        // 2. Hier rufen wir unsere neue SMS-Funktion auf
                        sendSOSMessage()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.15))
                                .frame(width: 240, height: 240)
                                .scaleEffect(animateCircles ? 1.15 : 1.0)
                            
                            Circle()
                                .fill(LinearGradient(colors: [Color.blue, Color(red: 30/255, green: 100/255, blue: 250/255)], startPoint: .top, endPoint: .bottom))
                                .frame(width: 190, height: 190)
                                .shadow(color: .blue.opacity(0.3), radius: 20)
                            
                            VStack(spacing: 12) {
                                Image(systemName: "iphone.radiowaves.left.and.right")
                                    .font(.system(size: 45))
                                Text("Nachricht mit\nStandort\nsenden")
                                    .font(.system(size: 17, weight: .bold))
                                    .multilineTextAlignment(.center)
                            }
                            .foregroundColor(.white)
                        }
                    }
                    
                    // 2. Notruf 112
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        
                        // Wir bauen die URL direkt. Wichtig: Keine Leerzeichen!
                        if let url = URL(string: "tel://112") {
                            // Wir nutzen .open direkt, da der Simulator tel:// oft blockiert,
                            // ein echtes iPhone es aber ausführt.
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                    }) {
                        // ... Dein Design bleibt EXAKT gleich ...
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.05))
                                .frame(width: 170, height: 170)
                            
                            Circle()
                                .fill(Color(red: 45/255, green: 45/255, blue: 70/255))
                                .frame(width: 140, height: 140)
                            
                            VStack(spacing: 8) {
                                Image(systemName: "staroflife.fill")
                                    .font(.system(size: 35))
                                Text("Notruf 112")
                                    .font(.system(size: 17, weight: .bold))
                            }
                            .foregroundColor(.white.opacity(0.9))
                        }
                    }
                       
                            
                                         }
                
                Spacer()
                
                // MARK: - Footer Text & Quick Start
                VStack(spacing: 30) {
                    Text("Du bist nicht allein. Hilfe ist nur einen\nTastendruck entfernt.")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    // Der "Status"-Button für Atemübungen
                    Button(action: {
                        withAnimation(.spring()) {
                            isPresented = false
                            selectedTab = "wind" // Wechselt zum Atem-Tab
                        }
                    }) {
                        HStack(spacing: 15) {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 10, height: 10)
                                .shadow(color: .blue, radius: 5)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("STATUS")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.4))
                                Text("Mit den Atemübungen starten?")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                            .lineLimit(1) // <--- Erzwingt eine einzige Zeile
                                            .fixedSize(horizontal: true, vertical: false)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "ellipsis")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 22)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                )
                        )
                    }
                    .padding(.horizontal, 25)
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            // Startet die sanfte Animation der Kreise
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                animateCircles = true
            }
        }
    }
    
    private func sendSOSMessage() {
            // 1. Kontakte laden
            var savedContacts: [EmergencyContact] = []
            if let decoded = try? JSONDecoder().decode([EmergencyContact].self, from: contactsData) {
                savedContacts = decoded
            }
            
            // 2. Nummern extrem sauber bereinigen (nur Ziffern und +)
            let charset = CharacterSet.decimalDigits.inverted.subtracting(CharacterSet(charactersIn: "+"))
            let cleanedNumbers = savedContacts.map {
                $0.phoneNumber.components(separatedBy: charset).joined()
            }
            
            // Falls keine Kontakte da sind, abbrechen
            guard !cleanedNumbers.isEmpty else { return }
            
            // 3. Empfänger-String bauen
            // Apple nutzt manchmal ',' und manchmal ';' – wir nehmen hier das Standard-Komma
            let recipients = cleanedNumbers.joined(separator: ",")
            
            // 4. Nachrichtentext
            let message = "Ich benötige Hilfe! Hier ist mein Standort: [Standort folgt]"
            guard let encodedMessage = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
            
            // 5. Den URL-String bauen
            // Wir nutzen hier das Format für Gruppen-SMS
            let urlString = "sms:\(recipients)&body=\(encodedMessage)"
            
            if let url = URL(string: urlString) {
                UIApplication.shared.open(url)
            }
        }
}

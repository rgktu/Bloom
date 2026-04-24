import SwiftUI

struct SOSStartView: View {
    @Binding var isPresented: Bool
    @Binding var selectedTab: String
    @State private var animateCircles = false
    
    @AppStorage("emergency_contacts") private var contactsData: Data = Data()
    
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 17/255, blue: 33/255)
                .ignoresSafeArea()
            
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
                Text("Hilfe rufen")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                
                Spacer()
                
                VStack(spacing: 50) {
                    
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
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
                    
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        
                        if let url = URL(string: "tel://112") {
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                    }) {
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
                
                VStack(spacing: 30) {
                    Text("Du bist nicht allein. Hilfe ist nur einen\nTastendruck entfernt.")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            isPresented = false
                            selectedTab = "wind"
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
                                    .lineLimit(1)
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
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                animateCircles = true
            }
        }
    }
    
    private func sendSOSMessage() {
        var savedContacts: [EmergencyContact] = []
        if let decoded = try? JSONDecoder().decode([EmergencyContact].self, from: contactsData) {
            savedContacts = decoded
        }
        
        let charset = CharacterSet.decimalDigits.inverted.subtracting(CharacterSet(charactersIn: "+"))
        let cleanedNumbers = savedContacts.map {
            $0.phoneNumber.components(separatedBy: charset).joined()
        }
        
        guard !cleanedNumbers.isEmpty else { return }
        
        let recipients = cleanedNumbers.joined(separator: ",")
        let message = "Ich benötige Hilfe! Hier ist mein Standort: [Standort folgt]"
        guard let encodedMessage = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        
        let urlString = "sms:\(recipients)&body=\(encodedMessage)"
        
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

import SwiftUI
import CoreLocation
import MessageUI
import Combine

struct SOSStartView: View {
    @Binding var isPresented: Bool
    @Binding var selectedTab: String
    @State private var animateCircles = false
    
    @AppStorage("emergency_contacts") private var contactsData: Data = Data()
    
    @StateObject private var locationManager = LocationManager()
    @State private var showMessageComposer = false
    @State private var messageBody = ""
    @State private var recipients: [String] = []
    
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
                        prepareSOS()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.15))
                                .frame(width: 240, height: 240)
                                .scaleEffect(animateCircles ? 1.15 : 1.0)
                            
                            Circle()
                                .fill(LinearGradient(
                                    colors: [Color.blue, Color(red: 30/255, green: 100/255, blue: 250/255)],
                                    startPoint: .top,
                                    endPoint: .bottom))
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
                            UIApplication.shared.open(url)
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
                
                Text("Du bist nicht allein. Hilfe ist nur einen Tastendruck entfernt.")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showMessageComposer) {
            MessageComposer(recipients: recipients, body: messageBody)
        }
        .onAppear {
            locationManager.requestPermission()
            
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                animateCircles = true
            }
        }
    }
    
    private func prepareSOS() {
        guard MFMessageComposeViewController.canSendText() else {
            print("SMS not available")
            return
        }
        
        var savedContacts: [EmergencyContact] = []
        
        if let decoded = try? JSONDecoder().decode([EmergencyContact].self, from: contactsData) {
            savedContacts = decoded
        }
        
        let charset = CharacterSet.decimalDigits.inverted.subtracting(CharacterSet(charactersIn: "+"))
        
        let numbers = savedContacts.map {
            $0.phoneNumber.components(separatedBy: charset).joined()
        }
        
        guard !numbers.isEmpty else { return }
        
        recipients = numbers
        
        // 👉 WICHTIG: Standort sicher holen
        if let location = locationManager.location {
            let lat = location.coordinate.latitude
            let lon = location.coordinate.longitude
            
            let mapsLink = "https://maps.apple.com/?ll=\(lat),\(lon)"
            
            messageBody = """
            🚨 NOTFALL!
            Ich benötige Hilfe!
            
            Mein Standort:
            \(mapsLink)
            """
            
            showMessageComposer = true
            
        } else {
            // 👉 Falls Standort noch nicht da ist → kurz warten & retry
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                prepareSOS()
            }
        }
    }
}

////////////////////////////////////////////////////////////

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    @Published var location: CLLocation?
    
    override init() {
        super.init()
        manager.delegate = self
    }
    
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
    }
}

////////////////////////////////////////////////////////////

struct MessageComposer: UIViewControllerRepresentable {
    var recipients: [String]
    var body: String
    
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.recipients = recipients
        vc.body = body
        vc.messageComposeDelegate = context.coordinator
        return vc
    }
    
    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                          didFinishWith result: MessageComposeResult) {
            controller.dismiss(animated: true)
        }
    }
}

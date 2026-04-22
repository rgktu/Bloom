import SwiftUI
import FirebaseAuth

struct EmergencyContact: Identifiable, Codable {
    var id = UUID()
    var name: String
    var phoneNumber: String
    var relation: String
}

struct Notfallkontakte: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var manager: DiaryManager
    
    let bgDark = Color(red: 10/255, green: 20/255, blue: 40/255)
    let accentBlue = Color(red: 55/255, green: 130/255, blue: 250/255)
    
    @State private var showAddSheet = false
    
    private var currentUserID: String {
        Auth.auth().currentUser?.uid ?? "Guest"
    }
    
    var body: some View {
        ZStack {
            bgDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // --- CUSTOM HEADER (Zentriert wie im Account-Screen) ---
                customHeader
                
                // --- TITEL BEREICH ---
                VStack(spacing: 15) {
                    Image(systemName: "phone.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(accentBlue)
                        .shadow(color: accentBlue.opacity(0.4), radius: 15)
                    
                    Text("Notfallkontakte")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Diese Personen können dir im Ernstfall helfen.")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding(.top, 10)
                .padding(.bottom, 25)
                
                // MARK: - SCROLLBARER BEREICH
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 15) {
                        if manager.emergencyContacts.isEmpty {
                            VStack(spacing: 10) {
                                Text("Noch keine Kontakte")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.5))
                                Text("Deine Kontakte werden sicher in der Cloud gespeichert.")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            .padding(.vertical, 50)
                        } else {
                            ForEach(manager.emergencyContacts) { contact in
                                ContactRow(contact: contact)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            withAnimation {
                                                manager.deleteEmergencyContact(contactID: contact.id)
                                            }
                                        } label: {
                                            Label("Kontakt löschen", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        
                        // Hinzufügen Button
                        Button(action: { showAddSheet.toggle() }) {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Hinzufügen")
                            }
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                                    .foregroundColor(.white.opacity(0.2))
                            )
                        }
                        .padding(.top, 10)
                        
                        Color.clear.frame(height: 120)
                    }
                    .padding(.horizontal, 25)
                }
            }
            
            // MARK: - FIXIERTE INFO-BOX
            VStack {
                Spacer()
                HStack(alignment: .top, spacing: 15) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(accentBlue)
                    
                    Text("Wende dich im akuten Notfall bitte immer an den Notruf (112) oder die Telefonseelsorge (0800 1110111).")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(20)
                .background(BlurView(style: .systemThinMaterialDark).cornerRadius(20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .padding(.horizontal, 25)
                .padding(.bottom, 20)
            }
        }
        // Das hier entfernt den zweiten, automatischen Pfeil:
        .navigationBarBackButtonHidden(true)
        .id(currentUserID)
        .onAppear {
            manager.loadLocalContacts()
            manager.fetchEmergencyContacts()
        }
        .sheet(isPresented: $showAddSheet) {
            AddContactSheet { newContact in
                manager.addEmergencyContact(
                    name: newContact.name,
                    phone: newContact.phoneNumber,
                    relation: newContact.relation
                )
            }
        }
    }
    
    // --- Korrigierte Header Komponente (Zentriert) ---
    private var customHeader: some View {
        ZStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(12)
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
                Spacer()
            }
            
            Text("Notfallkontakte")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
    }
    
    // MARK: - Kontakt Zeile
    struct ContactRow: View {
        let contact: EmergencyContact
        let accentBlue = Color(red: 55/255, green: 130/255, blue: 250/255)
        let cardBlue = Color(red: 25/255, green: 31/255, blue: 50/255)
        
        var body: some View {
            HStack(spacing: 15) {
                Image(systemName: "person.fill")
                    .foregroundColor(.white.opacity(0.5))
                    .frame(width: 45, height: 45)
                    .background(Circle().fill(Color.white.opacity(0.1)))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(contact.name + (contact.relation.isEmpty ? "" : " (\(contact.relation))"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    Text(contact.phoneNumber)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.4))
                }
                
                Spacer()
                
                Button(action: { callNumber(contact.phoneNumber) }) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                        .frame(width: 45, height: 45)
                        .background(Circle().fill(accentBlue.opacity(0.2)))
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
            .background(cardBlue.opacity(0.8))
            .cornerRadius(20)
        }
        
        private func callNumber(_ number: String) {
            let cleanedNumber = number.filter { "0123456789+".contains($0) }
            if let url = URL(string: "tel://\(cleanedNumber)") {
                UIApplication.shared.open(url)
            }
        }
    }
    
    // MARK: - AddContactSheet
    struct AddContactSheet: View {
        @Environment(\.dismiss) var dismiss
        @State private var name = ""
        @State private var relation = ""
        @State private var phone = ""
        var onSave: (EmergencyContact) -> Void
        
        let bgDark = Color(red: 13/255, green: 16/255, blue: 28/255)
        let cardBlue = Color(red: 25/255, green: 31/255, blue: 50/255)
        let accentBlue = Color(red: 55/255, green: 130/255, blue: 250/255)
        
        var body: some View {
            NavigationStack {
                ZStack {
                    bgDark.ignoresSafeArea()
                    VStack(alignment: .leading, spacing: 30) {
                        Text("Neuer Kontakt")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                        VStack(spacing: 0) {
                            customField(placeholder: "Name", text: $name)
                            Divider().background(Color.white.opacity(0.05)).padding(.horizontal)
                            customField(placeholder: "Beziehung (z.B. Mutter)", text: $relation)
                            Divider().background(Color.white.opacity(0.05)).padding(.horizontal)
                            customField(placeholder: "Telefonnummer", text: $phone)
                                .keyboardType(.phonePad)
                        }
                        .background(cardBlue)
                        .cornerRadius(20)
                        Spacer()
                    }
                    .padding(.horizontal, 25)
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Abbrechen") { dismiss() }.foregroundColor(.white.opacity(0.6))
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Speichern") {
                            onSave(EmergencyContact(name: name, phoneNumber: phone, relation: relation))
                            dismiss()
                        }
                        .fontWeight(.bold)
                        .foregroundColor(name.isEmpty || phone.isEmpty ? .white.opacity(0.2) : accentBlue)
                        .disabled(name.isEmpty || phone.isEmpty)
                    }
                }
            }
        }
        
        func customField(placeholder: String, text: Binding<String>) -> some View {
            TextField("", text: text, prompt: Text(placeholder).foregroundColor(.white.opacity(0.2)))
                .padding(20)
                .foregroundColor(.white)
        }
    }
    
    struct BlurView: UIViewRepresentable {
        var style: UIBlurEffect.Style
        func makeUIView(context: Context) -> UIVisualEffectView {
            return UIVisualEffectView(effect: UIBlurEffect(style: style))
        }
        func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
    }
}

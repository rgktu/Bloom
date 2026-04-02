import SwiftUI

// MARK: - Datenmodell
struct EmergencyContact: Identifiable, Codable {
    var id = UUID()
    var name: String
    var phoneNumber: String
    var relation: String
}

// MARK: - Hauptansicht
struct Notfallkontakte: View {
    @Environment(\.dismiss) var dismiss
    
    // Farben für das einheitliche Design
    let bgDark = Color(red: 10/255, green: 20/255, blue: 40/255)
    let accentBlue = Color(red: 55/255, green: 130/255, blue: 250/255)
    
    @AppStorage("emergency_contacts") private var contactsData: Data = Data()
    @State private var contacts: [EmergencyContact] = []
    @State private var showAddSheet = false
    
    var body: some View {
        ZStack {
            bgDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 15) {
                    Image(systemName: "phone.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(accentBlue)
                        .shadow(color: accentBlue.opacity(0.4), radius: 15)
                    
                    Text("Notfallkontakte")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Diese Personen können dir im Ernstfall helfen. Du kannst sie jederzeit schnell erreichen.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding(.top, 60)
                .padding(.bottom, 30)
                
                // Liste
                List {
                    Group {
                        if contacts.isEmpty {
                            Text("Noch keine Kontakte hinzugefügt")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.3))
                                .frame(maxWidth: .infinity)
                                .listRowBackground(Color.clear)
                                .padding(.vertical, 30)
                        } else {
                            ForEach(contacts) { contact in
                                ContactRow(contact: contact)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            deleteContact(contact)
                                        } label: {
                                            Label("Löschen", systemImage: "trash")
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
                        .listRowBackground(Color.clear)
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    }
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                
                // Info Box unten
                HStack(alignment: .top, spacing: 15) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(accentBlue)
                    
                    Text("Wende dich im akuten Notfall bitte immer an den Notruf (112) oder die Telefonseelsorge (0800 1110111).")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                        .lineSpacing(3)
                }
                .padding(20)
                .background(Color.white.opacity(0.05))
                .cornerRadius(20)
                .padding(.horizontal, 25)
                .padding(.bottom, 30)
            }
        }
        .onAppear(perform: loadContacts)
        .sheet(isPresented: $showAddSheet) {
            AddContactSheet { newContact in
                contacts.append(newContact)
                saveContacts()
            }
        }
    }
    
    private func saveContacts() {
        if let encoded = try? JSONEncoder().encode(contacts) {
            contactsData = encoded
        }
    }
    
    private func loadContacts() {
        if let decoded = try? JSONDecoder().decode([EmergencyContact].self, from: contactsData) {
            contacts = decoded
        }
    }
    
    private func deleteContact(_ contact: EmergencyContact) {
        contacts.removeAll { $0.id == contact.id }
        saveContacts()
    }
}

// MARK: - Kontakt Zeile (Das von dir gewünschte Design)
struct ContactRow: View {
    let contact: EmergencyContact
    let accentBlue = Color(red: 55/255, green: 130/255, blue: 250/255)
    let cardBlue = Color(red: 25/255, green: 31/255, blue: 50/255)
    
    var body: some View {
        HStack(spacing: 15) {
            // Profil-Icon links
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
            
            // ANRUF BUTTON (mit Glow und Anruf-Logik)
            Button(action: {
                callNumber(contact.phoneNumber)
            }) {
                Image(systemName: "phone.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                    .frame(width: 45, height: 45)
                    .background(
                        Circle()
                            .fill(accentBlue.opacity(0.2))
                            .overlay(Circle().stroke(accentBlue.opacity(0.3), lineWidth: 1))
                    )
                    .shadow(color: accentBlue.opacity(0.3), radius: 5)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
        .background(cardBlue.opacity(0.8))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
    
    private func callNumber(_ number: String) {
        // Bereinigt die Nummer für den tel:// Prompt
        let charset = CharacterSet.decimalDigits.inverted.subtracting(CharacterSet(charactersIn: "+"))
        let cleanedNumber = number.components(separatedBy: charset).joined()
        
        // Wir umgehen canOpenURL und öffnen die URL direkt, damit iOS den Anruf nicht blockiert
        if let url = URL(string: "tel://\(cleanedNumber)") {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}

// MARK: - Hinzufügen-Sheet (Ebenfalls im Design)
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
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Informationen")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.4))
                        
                        VStack(spacing: 0) {
                            customField(placeholder: "Name", text: $name)
                            Divider().background(Color.white.opacity(0.05)).padding(.horizontal)
                            customField(placeholder: "Beziehung (optional)", text: $relation)
                            Divider().background(Color.white.opacity(0.05)).padding(.horizontal)
                            customField(placeholder: "Telefonnummer", text: $phone)
                                .keyboardType(.phonePad)
                        }
                        .background(cardBlue)
                        .cornerRadius(20)
                    }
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

#Preview {
    Notfallkontakte()
        .preferredColorScheme(.dark)
}

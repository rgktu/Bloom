import SwiftUI
import PhotosUI

struct AccountEinstellungen: View {
    
    @EnvironmentObject var settings: UserSettings
    @Environment(\.dismiss) var dismiss
    
    // MARK: - States
    @State private var selectedItem: PhotosPickerItem? = nil
    @AppStorage("user_profile_image") private var profileImageData: Data?
    @State private var isPasswordVisible: Bool = false
    
    // MARK: - Colors
    private let bgDark = Color(red: 10/255, green: 20/255, blue: 40/255)
    private let cardBlue = Color(red: 25/255, green: 31/255, blue: 50/255)
    
    var body: some View {
        ZStack {
            bgDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                header
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 40) { // Etwas mehr Platz zwischen den Sektionen
                        profileSection
                        accountCard
                    }
                    .padding(.top, 20)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Header
    private var header: some View {
        ZStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .semibold))
                }
                Spacer()
            }
            
            Text("Account")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
    }
    
    // MARK: - Profile Image Section
    private var profileSection: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let data = profileImageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .foregroundColor(.white.opacity(0.1))
                    }
                }
                .scaledToFill()
                .frame(width: 110, height: 110)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                
                // Der Edit-Button
                Image(systemName: "pencil.circle.fill")
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: 30))
                    .background(Circle().fill(bgDark).padding(2))
                    .offset(x: 2, y: 2)
            }
        }
        .buttonStyle(.plain)
        .onChange(of: selectedItem) { oldItem, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    profileImageData = data
                }
            }
        }
    }
    
    // MARK: - Account Card
    private var accountCard: some View {
        VStack(spacing: 0) {
            accountField(label: "Name", text: $settings.name)
            
            customDivider
            
            accountField(label: "E-Mail", text: $settings.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
            
            customDivider
            
            passwordRow
        }
        .background(cardBlue)
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
    
    private var customDivider: some View {
        Divider()
            .background(Color.white.opacity(0.05))
            .padding(.leading, 20)
    }
    
    
    
    
    // MARK: - Password Row
    private var passwordRow: some View {
        HStack(spacing: 15) {
            Text("Passwort")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 80, alignment: .leading)
            
            Group {
                if isPasswordVisible {
                    TextField("Passwort", text: $settings.passwort)
                } else {
                    SecureField("Passwort", text: $settings.passwort)
                }
            }
            .font(.system(size: 15))
            .foregroundColor(.white)
            .tint(.white) // Cursor Farbe
            
            Button {
                isPasswordVisible.toggle()
            } label: {
                Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.3))
                    .frame(width: 44, height: 44) // Größere Touch-Area
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, 5) // Weniger rechts wegen Button-Frame
        .frame(height: 54)
    }
    
    
    
    // MARK: - Reusable Field
    private func accountField(label: String, text: Binding<String>) -> some View {
        HStack(spacing: 15) {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 80, alignment: .leading)
            
            TextField("", text: text)
                .font(.system(size: 15))
                .foregroundColor(.white)
                .tint(.white)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .frame(height: 54)
    }
}



struct AccountEinstellungen_Previews: PreviewProvider {
    static var previews: some View {
        AccountEinstellungen()
            .environmentObject(UserSettings())
            .preferredColorScheme(.dark)
    }
}

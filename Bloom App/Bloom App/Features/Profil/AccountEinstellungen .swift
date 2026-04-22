import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore

struct AccountEinstellungen: View {
    
    @EnvironmentObject var settings: UserSettings
    @Environment(\.dismiss) var dismiss
    
    // MARK: - States
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImage: UIImage? = nil
    @State private var isPasswordVisible: Bool = false
    
    // Status-Meldungen für den User
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isSaving = false
    
    // MARK: - Colors
    private let bgDark = Color(red: 10/255, green: 20/255, blue: 40/255)
    private let cardBlue = Color(red: 25/255, green: 31/255, blue: 50/255)
    private let accentBlue = Color(red: 55/255, green: 130/255, blue: 250/255)
    
    var body: some View {
        ZStack {
            bgDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                customHeader
                
            
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 30) {
                        profileSection
                        
                        VStack(spacing: 20) {
                            accountCard
                            
                            let isGuest = Auth.auth().currentUser?.isAnonymous ?? true

                            Button(action: {
                                saveAllChanges()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    settings.lastImageUpdate = Date().timeIntervalSince1970
                                }
                            }) {
                                if isSaving {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(isGuest ? "Registrierung erforderlich" : "Änderungen speichern")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(isGuest ? .white.opacity(0.5) : .white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(isGuest ? Color.white.opacity(0.1) : accentBlue)
                            .cornerRadius(16)
                            .padding(.horizontal, 20)
                            .disabled(isGuest || isSaving)
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
        // WICHTIG: Diese Logik hat gefehlt! Sie verarbeitet das ausgewählte Bild.
        .onChange(of: selectedItem) { oldValue, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    self.profileImage = uiImage
                    uploadProfileImage(uiImage: uiImage)
                }
            }
        }
        .alert("Account", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    
    

    private var customHeader: some View {
        ZStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(12) // Vergrößert den Klickbereich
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
    
    
    // MARK: - Profile Image Section
    private var profileSection: some View {
        let isGuest = Auth.auth().currentUser?.isAnonymous ?? true
        
        return PhotosPicker(selection: $selectedItem, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let uiImage = profileImage {
                        Image(uiImage: uiImage)
                            .resizable()
                    } else if !settings.profileImageURL.isEmpty, let url = URL(string: settings.profileImageURL) {
                        AsyncImage(url: url) { image in
                            image.resizable()
                        } placeholder: {
                            ProgressView().tint(.white)
                        }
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
                .id(settings.lastImageUpdate)
                
                if isGuest {
                    Image(systemName: "lock.circle.fill")
                        .foregroundColor(.white.opacity(0.6))
                        .font(.system(size: 30))
                        .background(Circle().fill(bgDark).padding(2))
                        .offset(x: 2, y: 2)
                } else if isSaving {
                    ProgressView()
                        .background(Circle().fill(bgDark).frame(width: 35, height: 35))
                        .offset(x: 2, y: 2)
                } else {
                    Image(systemName: "pencil.circle.fill")
                        .symbolRenderingMode(.multicolor)
                        .font(.system(size: 30))
                        .background(Circle().fill(bgDark).padding(2))
                        .offset(x: 2, y: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isGuest || isSaving)
    }

    // MARK: - Account Card
    private var accountCard: some View {
        let isGuest = Auth.auth().currentUser?.isAnonymous ?? true
        
        return VStack(spacing: 0) {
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
        .disabled(isGuest)
        .opacity(isGuest ? 0.6 : 1.0)
    }
    
    private var customDivider: some View {
        Divider()
            .background(Color.white.opacity(0.05))
            .padding(.leading, 20)
    }
    
    private var passwordRow: some View {
        HStack(spacing: 15) {
            Text("Passwort")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 80, alignment: .leading)
            
            Group {
                if isPasswordVisible {
                    TextField("Neues Passwort", text: $settings.passwort)
                } else {
                    SecureField("Neues Passwort", text: $settings.passwort)
                }
            }
            .font(.system(size: 15))
            .foregroundColor(.white)
            .tint(.white)
            
            Button {
                isPasswordVisible.toggle()
            } label: {
                Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.3))
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, 5)
        .frame(height: 54)
    }
    
    // MARK: - CLOUD LOGIK
    private func uploadProfileImage(uiImage: UIImage) {
        guard let uid = Auth.auth().currentUser?.uid,
              let imageData = uiImage.jpegData(compressionQuality: 0.5) else { return }
        
        isSaving = true
        let cloudName = "dbyzw701t"
        let uploadPreset = "bloom_preset"
        
        let urlString = "https://api.cloudinary.com/v1_1/\(cloudName)/image/upload"
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"upload_preset\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(uploadPreset)\r\n".data(using: .utf8)!)
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"profile.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let secureURL = json["secure_url"] as? String {
                
                DispatchQueue.main.async {
                    self.settings.profileImageURL = secureURL
                    self.settings.lastImageUpdate = Date().timeIntervalSince1970
                    self.profileImage = uiImage
                    self.isSaving = false
                }
                
                let db = Firestore.firestore()
                db.collection("users").document(uid).setData(["profileImageURL": secureURL], merge: true)
            } else {
                DispatchQueue.main.async { self.isSaving = false }
            }
        }.resume()
    }
    
    private func saveAllChanges() {
        guard let user = Auth.auth().currentUser else { return }
        isSaving = true
        
        var passwordWasChanged = false
        var emailUpdateWasStarted = false
        
        let finishUpdate = {
            let db = Firestore.firestore()
            db.collection("users").document(user.uid).updateData([
                "email": settings.email,
                "name": settings.name
            ]) { error in
                self.isSaving = false
                if let error = error {
                    self.alertMessage = "Fehler beim Speichern: \(error.localizedDescription)"
                } else {
                    self.settings.lastImageUpdate = Date().timeIntervalSince1970
                    
                    if passwordWasChanged && emailUpdateWasStarted {
                        self.alertMessage = "Passwort geändert und Bestätigungs-Link gesendet!"
                    } else if passwordWasChanged {
                        self.alertMessage = "Passwort geändert."
                        self.settings.passwort = ""
                    } else if emailUpdateWasStarted {
                        self.alertMessage = "Bestätigungs-Link gesendet."
                    } else {
                        self.alertMessage = "Änderungen gespeichert."
                    }
                }
                self.showAlert = true
            }
        }

        if !settings.passwort.isEmpty {
            if settings.passwort.count < 6 {
                self.alertMessage = "Passwort zu kurz (min. 6 Zeichen)."
                self.isSaving = false
                self.showAlert = true
                return
            }
            user.updatePassword(to: settings.passwort) { error in
                if let error = error {
                    handleError(error, context: "Passwort")
                    return
                }
                passwordWasChanged = true
                if user.email != settings.email {
                    emailUpdateWasStarted = true
                    startEmailUpdate(user: user, completion: finishUpdate)
                } else {
                    finishUpdate()
                }
            }
        } else {
            if user.email != settings.email {
                emailUpdateWasStarted = true
                startEmailUpdate(user: user, completion: finishUpdate)
            } else {
                finishUpdate()
            }
        }
    }

    private func startEmailUpdate(user: User, completion: @escaping () -> Void) {
        user.sendEmailVerification(beforeUpdatingEmail: settings.email) { error in
            if let error = error {
                handleError(error, context: "E-Mail")
            } else {
                completion()
            }
        }
    }
    
    private func handleError(_ error: Error, context: String) {
        self.isSaving = false
        let errorCode = (error as NSError).code
        if errorCode == AuthErrorCode.requiresRecentLogin.rawValue {
            self.alertMessage = "Bitte neu einloggen für diese Änderung."
        } else {
            self.alertMessage = "Fehler: \(error.localizedDescription)"
        }
        self.showAlert = true
    }
    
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

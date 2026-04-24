import SwiftUI

struct SofortHilfe: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("Sofort-Hilfe")
                    .font(.title.bold())
                    .foregroundColor(.white)
                
                VStack(spacing: 15) {
                    Text("In Bearbeitung")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Hier findest du bald schnelle Hilfe-Optionen und Sofort-Maßnahmen für akute Momente.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 30)
                }
                
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.2)
                    .padding(.top, 10)
                
                Spacer()
            }
            .padding(.top, 50)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                }
            }
        }
    }
}

#Preview {
    SofortHilfe()
}

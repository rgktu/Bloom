// Master

// Navigation route for package flow
enum PackageRoute {
    case kopf
    case arme
    case oberkoerper
    case beine
}

import SwiftUI

struct MasterView: View {
    var onCancelAll: () -> Void
    @State private var currentPackage: PackageRoute = .kopf

    var body: some View {
        ZStack(alignment: .top) { // Richtet das X oben aus
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                switch currentPackage {
                case .kopf:
                    KopfPaketView(onNext: { currentPackage = .arme })
                case .arme:
                    ArmePaketView(onNext: { currentPackage = .oberkoerper })
                case .oberkoerper:
                    OberkoerperPaketView(onNext: { currentPackage = .beine })
                case .beine:
                    BeinePaketView(onNext: { withAnimation { onCancelAll() } })
                }
            }
            .padding(.bottom, 100) // 👈 DAS ist der entscheidende Fix

            // Das X oben rechts
            // Das X oben LINKS
            .overlay(alignment: .topLeading) {
                HStack {
                    Button(action: { onCancelAll() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle().fill(Color.white.opacity(0.12))
                            )
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)   // 🔥 gleich wie in deinen Paket-Views
                .padding(.top, 20)          // 🔥 Feintuning für gleiche Höhe
            
            }
        }
    }
}

#Preview {
    MasterView(onCancelAll: {}) // Hier das "{}" ergänzen
}

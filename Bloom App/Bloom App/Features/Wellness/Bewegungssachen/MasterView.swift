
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
        ZStack(alignment: .top) {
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
            .padding(.bottom, 100)

            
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
                .padding(.horizontal, 24)
                .padding(.top, 20)
            
            }
        }
    }
}

#Preview {
    MasterView(onCancelAll: {})
}

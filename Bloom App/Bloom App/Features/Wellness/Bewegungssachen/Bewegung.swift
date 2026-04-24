import SwiftUI

struct Bewegung: View {
    @State private var exerciseState: ExerciseState = .ready
    enum ExerciseState { case ready, active }
    
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            switch exerciseState {
            case .ready:
                VStack(spacing: 0) {
                    
                    Spacer().frame(height: 30)
                    
                    Text("Tägliche Bewegung")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Sanfte Mobilisierung für den ganzen Körper")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.top, 10)
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.easeInOut) { exerciseState = .active }
                    }) {
                        VStack(spacing: 25) {
                            ZStack {
                                Circle().fill(Color.blue.opacity(0.15)).frame(width: 150, height: 150).blur(radius: 12)
                                Circle().fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .top, endPoint: .bottom)).frame(width: 110, height: 110)
                                Image(systemName: "figure.walk").font(.system(size: 50)).foregroundColor(.white)
                            }
                            Text("ÜBUNG STARTEN").font(.headline).fontWeight(.bold).foregroundColor(.white).tracking(3)
                        }
                    }
                    .padding(.bottom, 80)
                    
                    Spacer()
                }
                
            case .active:
                
                MasterView(onCancelAll: {
                    withAnimation {
                        exerciseState = .ready
                    }
                })
                .transition(.opacity)
            }
        }
        .navigationBarHidden(true) 
    }
}
#Preview {
    Bewegung()
}

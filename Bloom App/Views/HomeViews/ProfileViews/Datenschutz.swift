//
//
//  AccountEInstellungen.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//

//
//  Datenschutz.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//

import SwiftUI

struct Datenschutz: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue.opacity(0.8))
                
                Text("Datenschutz")
                    .font(.title.bold())
                    .foregroundColor(.white)
                
                ScrollView {
                    Text("Deine Daten gehören dir. Bloom speichert alle Informationen lokal auf deinem Gerät. Wir haben keinen Zugriff auf deine persönlichen Notizen oder Kontakte.\n\nEine ausführliche Datenschutzerklärung wird hier in Kürze ergänzt.")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .frame(maxHeight: 300)
                
                ProgressView()
                    .tint(.white)
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left").foregroundColor(.white)
                }
            }
        }
    }
}

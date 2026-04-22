//
//
//  AccountEInstellungen.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//

//
//  HilfeInfo.swift
//  Bloom App
//
//  Created by TA613 on 11.02.26.
//

import SwiftUI

struct HilfeInfo: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255).ignoresSafeArea()
            
            VStack(spacing: 25) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)
                
                VStack(spacing: 8) {
                    Text("Hilfe & Support")
                        .font(.title.bold())
                        .foregroundColor(.white)
                    Text("Version 2.4.0")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.4))
                }
                
                VStack(alignment: .leading, spacing: 15) {
                    InfoLinkRow(title: "FAQ", icon: "list.bullet.rectangle")
                    InfoLinkRow(title: "Kontakt", icon: "envelope.fill")
                    InfoLinkRow(title: "Tutorial ansehen", icon: "play.tv.fill")
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(15)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.top, 40)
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

struct InfoLinkRow: View {
    let title: String
    let icon: String
    var body: some View {
        HStack {
            Image(systemName: icon).frame(width: 30)
            Text(title)
            Spacer()
            Image(systemName: "arrow.up.right").font(.caption).opacity(0.5)
        }
        .foregroundColor(.white)
    }
}
#Preview {
    NavigationView {
        HilfeInfo()
    }
}

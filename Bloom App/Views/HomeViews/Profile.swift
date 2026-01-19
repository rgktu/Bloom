//
//  Profile.swift
//  Bloom App
//
//  Created by Göktu on 18.01.26.
//

import SwiftUI

struct Profil: View { // Xcode nutzt oft Unterstriche für Leerzeichen in Dateinamen
    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("Mein Profil")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 20)
                
                // Profilbild Platzhalter
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.white.opacity(0.2))
                    .padding(.top, 20)
                
                Text("Max Mustermann")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                // Einstellungen Liste
                VStack(spacing: 1) {
                    ProfileRow(icon: "bell.fill", title: "Erinnerungen")
                    ProfileRow(icon: "lock.fill", title: "Datenschutz")
                    ProfileRow(icon: "arrow.right.square.fill", title: "Abmelden")
                }
                .background(Color.white.opacity(0.05))
                .cornerRadius(20)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.bottom, 100)
        }
    }
}

struct ProfileRow: View {
    let icon: String
    let title: String
    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 30)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .opacity(0.3)
        }
        .foregroundColor(.white)
        .padding()
    }
}

struct Mein_Profil_Previews: PreviewProvider {
    static var previews: some View {
        Profil()
    }
}

//
//  Kalender.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import SwiftUI

struct Kalender: View {
    var body: some View {
        ZStack {
            // Dein gewohnter dunkler Hintergrund
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            Text("Kalender muss noch gemacht werden")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
    }
}

struct Kalender_Previews: PreviewProvider {
    static var previews: some View {
        Kalender()
    }
}

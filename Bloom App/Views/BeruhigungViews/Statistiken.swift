//
//  Statistiken.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import SwiftUI

struct Statistiken: View {
    var body: some View {
        ZStack {
            // Dein gewohnter dunkler Hintergrund
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
            Text("Statistiken muss noch gemacht werden")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
    }
}

struct Statistiken_Previews: PreviewProvider {
    static var previews: some View {
        Statistiken()
    }
}

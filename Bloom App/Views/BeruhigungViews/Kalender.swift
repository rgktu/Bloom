//
//  Kalender.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import SwiftUI

struct Kalender: View {
    @State private var selectedDate = Date()

    var body: some View {
        ZStack {
            Color(red: 10/255, green: 20/255, blue: 40/255)
                .ignoresSafeArea()
            
          
            VStack(spacing: 40) {
                DatePicker("Datum", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .padding(20)
                    .background(Color.white.opacity(80))
                    .cornerRadius(15)
                
              
                VStack(alignment: .leading) {
                    Text("Auswertung:")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    
                    Text("An diesem Tage hattest du eine Panikattacke")
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.9))
                                            .padding(.bottom, 10)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(15)
                                }
                                .padding()
            
        }
    }
}

struct Kalender_Previews: PreviewProvider {
    static var previews: some View {
        Kalender()
    }
}

//
//  CheckboxStyle.swift
//  Bloom App
//
//  Created by Göktu on 17.01.26.
// Am 14.04.2026 von Joshua Verändert

import SwiftUI

struct CheckboxStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Image(systemName: configuration.isOn ? "checkmark.circle.fill" : "circle")
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundColor(configuration.isOn ? .blue : .gray.opacity(0.5))
                .onTapGesture {
                    configuration.isOn.toggle()
                }
            
            configuration.label
        }
    }
}
#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        
        Toggle("AGB akzeptieren", isOn: .constant(true))
            .toggleStyle(CheckboxStyle())
            .padding()
            .foregroundColor(.white)
    }
}

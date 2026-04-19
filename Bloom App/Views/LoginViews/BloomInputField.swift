//
//  BloomInputField.swift
//  Bloom App
//
//  Created by Göktu on 17.01.26.
//

import SwiftUI

struct BloomInputField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.gray)
            
            Group {
                if isSecure {
                    SecureField("", text: $text, prompt: Text(placeholder).foregroundColor(.gray.opacity(0.6)))
                } else {
                    TextField("", text: $text, prompt: Text(placeholder).foregroundColor(.gray.opacity(0.6)))
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            .foregroundColor(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }
}
#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        
        BloomInputField(
            label: "E-MAIL",
            placeholder: "Deine Mail",
            text: .constant("")
        )
        .padding()
    }
}

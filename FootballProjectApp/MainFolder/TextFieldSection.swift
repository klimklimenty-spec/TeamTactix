//
//  TextFieldSection.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

@available(iOS 15.0, *)
struct TextFieldSection: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let keyboardType: UIKeyboardType

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appSectionHeaderText)

            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(.appTextFieldPlaceholder))
                .keyboardType(keyboardType)
                .foregroundColor(.appTextWhite)
                .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                .background(Color.appTextFieldBackground)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.appTextFieldBackground.opacity(0.5), lineWidth: 1)
                )
        }
    }
}

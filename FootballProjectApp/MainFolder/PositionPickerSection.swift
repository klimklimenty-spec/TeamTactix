//
//  PositionPickerSection.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

struct PositionPickerSection: View {
    @Binding var selectedPosition: PlayerPosition
    private let positions = PlayerPosition.allCases

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Position/Role")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appSectionHeaderText)

            HStack {
                Picker("Position/Role", selection: $selectedPosition) {
                    ForEach(positions) { position in
                        Text(position.rawValue).tag(position)
                            .foregroundColor(.appTextWhite)
                    }
                }
                .pickerStyle(.menu)
                .accentColor(.appTextWhite)
                .padding(EdgeInsets(top: 0, leading: -6, bottom: 0, trailing: 0))
                
                Spacer()

             
            }
            .padding(.leading, 16)
            .frame(height: 48)
            .background(Color.appTextFieldBackground)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.appTextFieldBackground.opacity(0.5), lineWidth: 1)
            )
        }
    }
}

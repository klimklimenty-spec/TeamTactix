//
//  PlaceholderView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

// MARK: - Placeholder View
struct PlaceholderView: View {
    let imageName: String
    let text: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: imageName)
                .font(.system(size: 40))
                .foregroundColor(Color.appTextWhite.opacity(0.4))
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(Color.appTextWhite.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20) // Добавляем вертикальные отступы для плейсхолдера
        .background(Color.appCardBackground.opacity(0.5)) // Полупрозрачный фон
        .cornerRadius(12)
    }
}

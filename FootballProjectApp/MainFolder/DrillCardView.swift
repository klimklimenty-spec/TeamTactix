//
//  DrillCardView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct DrillCardView: View {
    let drill: DrillObject

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Фоновое изображение
            if let imageName = drill.imageName {
                Image(imageName) // Убедитесь, что изображения есть в Assets
                    .resizable()
                    .scaledToFill() // Заполняет, может обрезать
                    .frame(height: 200) // Высота карточки
                    .clipped()
            } else {
                Color.appTextFieldBackground // Плейсхолдер, если нет картинки
                    .frame(height: 200)
            }

            // Оверлей-градиент для лучшей читаемости текста
            Color.appDrillCardImageOverlay
                .frame(height: 200)


            VStack(alignment: .leading, spacing: 6) {
                Text(drill.name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appDrillCardTitle)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 13))
                        .foregroundColor(.appDrillCardDurationIcon)
                    Text("\(drill.durationMinutes) min")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.appDrillCardDurationText)
                }
            }
            .padding()
        }
        .frame(height: 200)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
    }
}

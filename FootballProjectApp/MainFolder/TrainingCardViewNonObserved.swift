//
//  TrainingCardViewNonObserved.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

struct TrainingCardViewNonObserved: View {
    let training: TrainingSessionObject // Просто принимаем объект TrainingSessionObject

    // Вспомогательные свойства для форматирования (можно вынести в DateHelpers, если еще не там)
    private var formattedTime: String {
        DateHelpers.formatTrainingTime(start: training.eventDateTime, durationMinutes: training.durationMinutes)
    }

    // Предполагаем, что "местоположение" пока статично или будет добавлено в TrainingSessionObject позже
    private let locationName: String = "Main Field"
    // Предполагаем, что тег "тип тренировки" пока статичен или будет добавлен позже
    private let trainingTypeTag: String = "Team"


    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Название тренировки
                Text(training.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.appTextWhite)
                    .lineLimit(2) // На случай длинных названий
                
                Spacer()
                
                // Тег "Team"
                if !trainingTypeTag.isEmpty { // Отображаем, если тег не пустой
                    Text(trainingTypeTag)
                        .font(.system(size: 12, weight: .medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.appTrainingTagBackground)
                        .foregroundColor(Color.appTrainingTagText)
                        .cornerRadius(6)
                }
            }

            // Время тренировки
            Text(formattedTime)
                .font(.system(size: 14))
                .foregroundColor(Color.appTextWhite.opacity(0.8))

            // Местоположение
            HStack(spacing: 6) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 13)) // Немного уменьшим иконку
                    .foregroundColor(Color.appLocationIconColor)
                Text(locationName)
                    .font(.system(size: 14))
                    .foregroundColor(Color.appTextWhite.opacity(0.8))
            }
        }
        .padding() // Внутренние отступы для контента карточки
        .background(Color.appCardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.appCardBorder, lineWidth: 1) // Тонкая граница, если нужна
        )
    }
}

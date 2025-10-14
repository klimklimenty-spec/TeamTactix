//
//  DrillDetailsView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

@available(iOS 15.0, *)
struct DrillDetailsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: DrillDetailsViewModel
    
    @State private var showingTimerView = false // Для перехода к экрану таймера

    init(drill: DrillObject) {
        _viewModel = StateObject(wrappedValue: DrillDetailsViewModel(drill: drill))
    }
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        let drill = viewModel.drill // Удобный доступ к объекту

        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack(spacing: 0) {
                // --- Custom Navigation Bar ---
                customNavBar(title: drill.name)
                    .padding(.bottom, 10)

                if #available(iOS 16.0, *) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            // --- Drill Image ---
                            drillImageSection(imageName: drill.imageName)
                            
                            // --- Info Cards (Duration & Repetitions) ---
                            HStack(spacing: 16) {
                                infoCard(
                                    iconName: "clock.fill",
                                    title: "Duration",
                                    value: "\(drill.durationMinutes) minutes"
                                )
                                if let repetitions = drill.repetitions, !repetitions.isEmpty {
                                    infoCard(
                                        iconName: "arrow.2.squarepath", // Или "repeat"
                                        title: "Repetitions",
                                        value: repetitions
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            // --- Description Section ---
                            descriptionSection(detailedDescription: drill.detailedDescription)
                                .padding(.horizontal, 20)
                            
                            Spacer() // Занимает место перед кнопкой таймера
                        }
                        .padding(.bottom, 20) // Отступ снизу для контента ScrollView
                    }
                    .scrollIndicators(.hidden)
                } else {
                    // Fallback on earlier versions
                }
                
                // --- Timer Button ---
                timerButton()
                    .padding(.horizontal, 20)
                    .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 10 : 20)
                    .padding(.top, 10)
            }
        }
        .fullScreenCover(isPresented: $showingTimerView) {
            TimerView(durationSeconds: viewModel.drill.durationMinutes * 60, drillName: viewModel.drill.name) // Создадим TimerView позже
        }
    }

    @ViewBuilder
    private func customNavBar(title: String) -> some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appTextWhite)
            }
            Spacer()
            Text(title)
                .font(.system(size: 20, weight: .bold)) // Чуть меньше, чем заголовок библиотеки
                .foregroundColor(.appTextWhite)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer()
            // Placeholder для выравнивания, если кнопка "назад" имеет другую ширину
             Image(systemName: "arrow.left").opacity(0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(height: 56)
    }

    @ViewBuilder
    private func drillImageSection(imageName: String?) -> some View {
        Group {
            if let name = imageName {
                Image(name) // Убедитесь, что изображения есть в Assets
                    .resizable()
                    .aspectRatio(contentMode: .fill) // Используем fill, чтобы заполнить ширину
                    .frame(height: 220) // Фиксированная высота для изображения
                    .clipped() // Обрезаем, если выходит за рамки
                    .cornerRadius(0) // Без скругления, если это полноэкранное изображение вверху
            } else {
                Color.appTextFieldBackground // Плейсхолдер
                    .frame(height: 220)
            }
        }
        // .padding(.horizontal, 20) // Если нужно, чтобы картинка имела отступы
        .padding(.bottom, 10) // Отступ после картинки
    }

    @ViewBuilder
    private func infoCard(iconName: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.system(size: 20))
                .foregroundColor(.appDetailInfoCardIconTint)
                .frame(width: 25, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.appTextSubtle)
                Text(value)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.appTextWhite)
                    .lineLimit(2) // На случай длинного текста повторений
            }
            Spacer() // Чтобы карточки занимали доступную ширину
        }
        .frame(height: 60)
        .padding()
        .background(Color.appDetailInfoCardBackground)
        .cornerRadius(10)
    }

    @ViewBuilder
    private func descriptionSection(detailedDescription: String) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Description")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appSectionHeaderColor) // Используем общий цвет для заголовков секций

            // Для форматирования "Setup:", "Execution:", "Variations:" как на скриншоте
            // можно либо парсить строку, либо хранить их как отдельные поля в DrillObject.
            // Для простоты пока просто отображаем весь текст.
            // Если нужно форматирование, потребуется более сложная логика или Markdown рендерер.
            
            // Пример простого выделения ключевых слов, если они есть в тексте
            FormattedDescriptionView(text: detailedDescription)
        }
    }
    
    @ViewBuilder
    private func timerButton() -> some View {
        Button {
            showingTimerView = true
        } label: {
            HStack {
                Image(systemName: "timer")
                Text("Start Timer")
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.appTimerButtonText)
            .frame(height: 52)
            .frame(maxWidth: .infinity)
            .background(Color.appTimerButtonBackground)
            .cornerRadius(12)
        }
    }
}

// Вспомогательный View для форматирования текста описания (простой пример)
@available(iOS 15, *)
struct FormattedDescriptionView: View {
    let text: String
    
    var body: some View {
        // Этот код просто разбивает текст на строки и применяет стили к ключевым словам.
        // Для полноценного Markdown или сложного форматирования потребуется более мощное решение.
        VStack(alignment: .leading, spacing: 8) {
            if #available(iOS 16.0, *) {
                ForEach(text.split(separator: "\n\n"), id: \.self) { paragraph in // Разделяем на параграфы
                    Text(attributedString(for: String(paragraph)))
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.appDescriptionTextColor)
                        .lineSpacing(5)
                }
            } else {
                // Fallback on earlier versions
            }
        }
    }

    private func attributedString(for paragraph: String) -> AttributedString {
        var attributedString = AttributedString(paragraph)
        
        let keywords = ["Setup:", "Execution:", "Variations:", "Focus:"]
        for keyword in keywords {
            if let range = attributedString.range(of: keyword) {
                attributedString[range].font = .system(size: 16, weight: .bold)
                attributedString[range].foregroundColor = .appDescriptionSubHeaderColor
            }
        }
        return attributedString
    }
}


// MARK: - Preview
struct DrillDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        // Нужен моковый DrillObject для превью
        let sampleDrill = PredefinedDrills.getAllPredefinedDrills().first ?? DrillObject(
            name: "Sample Drill",
            category: .ballControl,
            durationMinutes: 10,
            repetitions: "10 reps",
            shortDescription: "A sample drill.",
            detailedDescription: """
            **Focus:** This is a sample focus.

            **Setup:**
            This is the setup instruction.
            - Point 1
            - Point 2

            **Execution:**
            This is how to execute the drill.
            1. Step one.
            2. Step two.

            **Variations:**
            - Variation A.
            - Variation B.
            """,
            imageName: nil // Укажите имя изображения, если есть
        )
        
        if #available(iOS 15.0, *) {
            DrillDetailsView(drill: sampleDrill)
                .preferredColorScheme(.dark)
        } else {
            // Fallback on earlier versions
        }
    }
}

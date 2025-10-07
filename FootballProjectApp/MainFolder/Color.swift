//
//  Extension.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI
import RealmSwift

extension Color {
    static let appBackgroundDark = Color(hex: "0D1F3B") // Глубокий темно-синий
    
    // Акцентные цвета
    static let appBlueAccent = Color(hex: "4A90E2")     // Яркий синий для кнопок, активных элементов
    static let appTextWhite = Color.white
    static let appTextSubtle = Color.white.opacity(0.7) // Для подзаголовков и менее важного текста
    static let appButtonText = Color.white              // Текст на ярких кнопках
    
    // Цвета для элементов UI
    static let appImageBorder = Color(hex: "4A90E2").opacity(0.5) // Бордер для контейнера изображения (онбординг)
    static let appDotActive = Color(hex: "4A90E2")
    static let appDotInactive = Color.white.opacity(0.3) // Неактивные точки пейджера
    
    // Новые цвета для AddPlayerView
    static let appTextFieldBackground = Color(hex: "1B3050") // Фон для текстовых полей
    static let appTextFieldPlaceholder = Color(hex: "7B8FA6") // Цвет плейсхолдера
    static let appSectionHeaderText = Color.white.opacity(0.85) // Заголовки секций типа "Player Name"
    static let appPhotoPlaceholderCircleBG = Color(hex: "1B3050") // Фон круга для фото
    static let appPhotoPlaceholderIcon = Color(hex: "4A90E2") // Цвет иконки камеры
    static let appPhotoPlaceholderBorder = Color(hex: "4A90E2") // Цвет рамки круга для фото
    static let appPickerChevron = Color(hex: "90A4BE") // Цвет стрелки в пикере
    static let appCardBackground = Color(hex: "1E3A5F") // Фон для карточек игроков и тренировок
    static let appPlayerPlaceholderIconColor = Color.appBlueAccent // Синий для иконки человека
    static let appPlayerCardDetails = Color.white.opacity(0.7) // Для номера и позиции игрока
    static let appSectionHeaderColor = Color.appTextWhite // Для "Team Roster", "Training Schedule"
    static let appDateHeaderColor = Color.appTextWhite
    static let appDateSubHeaderColor = Color.appTextWhite.opacity(0.6) // Для "Tomorrow", "This week"
    static let appPlusButtonBackground = Color.appBlueAccent.opacity(0.8)
    static let appPlusButtonForeground = Color.appTextWhite
    static let appTrainingTagBackground = Color.appBlueAccent.opacity(0.3)
    static let appTrainingTagText = Color.appBlueAccent // Текст тега сделаем ярким синим на полупрозрачном фоне
    static let appLocationIconColor = Color.white.opacity(0.7)
    static let appCardBorder = Color.white.opacity(0.1)
    
    static let appSectionTitleColor = Color.appTextWhite.opacity(0.85) // Для "Attendance", "Notes"
    static let appPlayerRowBackground = Color(hex: "1B3050").opacity(0.7) // Фон строки игрока в списке посещаемости
    static let appToggleOffBackground = Color.gray.opacity(0.4) // Цвет выключенного Toggle
    static let appDeleteButtonBackground = Color(hex: "D0021B").opacity(0.2) // Полупрозрачный красный фон
    static let appDeleteButtonText = Color(hex: "D0021B") // Красный текст
    static let appNotesTextEditorBackground = Color(hex: "1B3050")
    static let appStrategyBoardHeader = Color.appTextWhite // Для заголовка "Strategy Board"
    static let appStrategyButtonBackground = Color.appBlueAccent // Для кнопки "+"
    static let appStrategyButtonForeground = Color.appButtonText
    static let appStrategyClearButtonBackground = Color(hex: "3A506B") // Темно-серый для кнопки "очистить"
    static let appStrategyClearButtonForeground = Color.appTextWhite.opacity(0.8)
    
    // Для токенов (примеры, можно расширить или сделать ColorPicker)
    static let tokenColorBlueDark = Color(hex: "2A5C9A")
    static let tokenColorBlueLight = Color(hex: "6CACEE")
    static let tokenColorRed = Color(hex: "D0021B")
    static let tokenColorYellow = Color(hex: "F5A623")
    static let tokenTextColor = Color.white // Для цифр на токенах
    
    static let appSegmentedControlBackground = Color.appTextFieldBackground // Похоже на фон поля ввода
    static let appSegmentedControlSelectedText = Color.appTextWhite
    static let appSegmentedControlUnselectedText = Color.appTextWhite.opacity(0.6)
    static let appSegmentedControlSelectedBackground = Color.appBlueAccent // Или другой выделяющий цвет
    
    static let appSearchFieldBackground = Color.appTextFieldBackground
    static let appSearchFieldPlaceholder = Color.appTextFieldPlaceholder
    static let appSearchFieldText = Color.appTextWhite
    static let appSearchFieldIcon = Color.appTextFieldPlaceholder
    
    static let appDrillCardImageOverlay = LinearGradient(
        gradient: Gradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.7)]),
        startPoint: .center,
        endPoint: .bottom
    )
    static let appDrillCardTitle = Color.appTextWhite
    static let appDrillCardDurationIcon = Color.appTextWhite.opacity(0.8)
    static let appDrillCardDurationText = Color.appTextWhite.opacity(0.8)
    static let appDetailInfoCardBackground = Color.appTextFieldBackground // Фон для карточек Duration/Repetitions
    static let appDetailInfoCardIconTint = Color.appBlueAccent
    static let appDescriptionTextColor = Color.appTextWhite.opacity(0.9)
    static let appDescriptionSubHeaderColor = Color.appBlueAccent // Для "Setup:", "Execution:"
    static let appTimerButtonBackground = Color.appBlueAccent
    static let appTimerButtonText = Color.appButtonText
    static let appTimerText = Color.appTextWhite
    static let appTimerProgressBackground = Color.appTextFieldBackground // Цвет фона круга прогресса
    static let appTimerProgressForeground = Color.appBlueAccent // Цвет активной части круга прогресса
    static let appTimerControlButtonBackground = Color.appTextFieldBackground
    static let appTimerControlButtonForeground = Color.appTextWhite
    static let appTimerResetButtonTint = Color.appBlueAccent
    static let appSettingsRowBackground = Color.appTextFieldBackground // Похоже на фон других интерактивных элементов
    static let appSettingsRowIconTint = Color.appBlueAccent // Для иконок слева
    static let appSettingsRowChevronTint = Color.appTextWhite.opacity(0.6) // Для стрелки ">"
    static let appSettingsDeleteText = Color(hex: "D0021B") // Красный для "Delete All Data"
    static let appSettingsVersionText = Color.appTextWhite.opacity(0.5) // Для текста версии
    static let appTabBarBackground = Color(hex: "0A182E") // Темнее, чем основной фон, или такой же
    static let appTabBarItemTint = Color.appTextWhite.opacity(0.6) // Цвет неактивной иконки и текста
    static let appTabBarItemSelectedTint = Color.appBlueAccent // Цвет активной иконки и текста
}

// Вспомогательное расширение для инициализации Color из HEX строки
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0) // Invalid hex
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension Date: @retroactive Identifiable {
    public var id: Date { self }
}

extension ObjectId: @retroactive Identifiable {
     public var id: ObjectId { self }
 }

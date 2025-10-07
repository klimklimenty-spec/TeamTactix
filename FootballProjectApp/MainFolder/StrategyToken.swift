//
//  StrategyToken.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct StrategyToken: Identifiable, Equatable {
    let id = UUID()
    var numberText: String? // Номер на токене (nil для мяча)
    var position: CGPoint   // Относительно renderedImageSize
    var color: Color?       // Цвет токена (nil для мяча)
    var isBall: Bool = false

    // Удобный инициализатор для игрока
    init(numberText: String, position: CGPoint, color: Color) {
        self.numberText = numberText
        self.position = position
        self.color = color
        self.isBall = false
    }

    // Удобный инициализатор для мяча
    init(isBall: Bool, position: CGPoint) {
        self.isBall = isBall
        self.position = position
        self.numberText = nil
        self.color = nil
    }
}

//
//  DraggableStrategyTokenView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct DraggableStrategyTokenView: View {
    @Binding var token: StrategyToken
    let fieldBounds: CGSize // Размер отображаемой картинки поля
    let tokenSize: CGFloat = 35 // Размер токена

    @GestureState private var currentDragTranslation: CGSize = .zero
    @State private var isDragging: Bool = false

    var body: some View {
        ZStack {
            if token.isBall {
                Image("soccer_ball_icon") // Убедитесь, что это изображение есть в Assets
                    .resizable()
                    .scaledToFit()
                    .frame(width: tokenSize, height: tokenSize)
            } else {
                Circle()
                    .fill(token.color ?? .gray) // Цвет токена или серый по умолчанию
                    .overlay(Circle().stroke(Color.black.opacity(0.4), lineWidth: 1))

                if let number = token.numberText {
                    Text(number)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color.tokenTextColor)
                }
            }
        }
        .frame(width: tokenSize, height: tokenSize)
        .shadow(color: .black.opacity(0.4), radius: isDragging ? 6 : 3, x: 0, y: isDragging ? 4 : 2)
        .scaleEffect(isDragging ? 1.15 : 1.0)
        .position(token.position)
        .offset(currentDragTranslation) // Применяем смещение во время перетаскивания
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .local) // .local, чтобы translation был относительно начала перетаскивания
                .updating($currentDragTranslation) { value, state, _ in
                    state = value.translation
                }
                .onChanged { _ in
                    if !isDragging { isDragging = true }
                }
                .onEnded { value in
                    isDragging = false
                    var newPosition = token.position
                    newPosition.x += value.translation.width
                    newPosition.y += value.translation.height

                    // Ограничиваем перемещение границами поля
                    let radius = tokenSize / 2
                    newPosition.x = max(radius, min(newPosition.x, fieldBounds.width - radius))
                    newPosition.y = max(radius, min(newPosition.y, fieldBounds.height - radius))
                    
                    token.position = newPosition
                }
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
    }
}

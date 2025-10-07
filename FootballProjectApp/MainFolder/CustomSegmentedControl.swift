//
//  CustomSegmentedControl.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct CustomSegmentedControl: View {
    @Binding var selectedCategory: DrillCategory
    let categories: [DrillCategory]
    var onSelectCategory: (DrillCategory) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories) { category in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            onSelectCategory(category)
                        }
                    }) {
                        Text(category.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                ZStack {
                                    if selectedCategory == category {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.appSegmentedControlSelectedBackground)
                                            .matchedGeometryEffect(id: "selectedCategoryBackground", in: namespace)
                                    }
                                }
                            )
                            .foregroundColor(selectedCategory == category ? .appSegmentedControlSelectedText : .appSegmentedControlUnselectedText)
                    }
                    .buttonStyle(PlainButtonStyle()) // Убираем стандартный стиль кнопки
                }
            }
            .padding(.horizontal, 10) // Внешние отступы для всего ScrollView
            .frame(height: 40) // Фиксированная высота для сегментированного контрола
        }
        .background(Color.appSegmentedControlBackground)
        .cornerRadius(10)
    }
    @Namespace private var namespace // Для анимации фона
}

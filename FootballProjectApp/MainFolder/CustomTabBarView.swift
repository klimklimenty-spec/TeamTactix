//
//  CustomTabBarView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct CustomTabBarView: View {
    @Binding var selectedTab: TabBarItem
    let items: [TabBarItem] = TabBarItem.allCases
    
    @Namespace private var namespace // Для возможной анимации выделения (если понадобится)

    var body: some View {
        HStack {
            ForEach(items) { item in
                tabBarButton(for: item)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 10) // Небольшие отступы по бокам
        .frame(height: 55 + (keyWindowSafeAreaInsets.bottom > 0 ? 0 : 10) ) // Высота TabBar + отступ для устройств без Safe Area снизу
        .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? 0 : 10) // Только если нет реального Safe Area
        .background(Color.appTabBarBackground)
        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: -2) // Тень сверху
    }

    @ViewBuilder
    private func tabBarButton(for item: TabBarItem) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = item
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: item.iconName)
                    .font(.system(size: 22)) // Размер иконки
                    // .frame(height: 24) // Фиксированная высота для иконки, чтобы текст не прыгал

                Text(item.title)
                    .font(.system(size: 10, weight: .medium)) // Размер текста

                // Пример индикатора выделения (можно убрать или кастомизировать)
                // if selectedTab == item {
                //     Rectangle()
                //         .fill(Color.appTabBarItemSelectedTint)
                //         .frame(width: 30, height: 3)
                //         .matchedGeometryEffect(id: "selectedTabIndicator", in: namespace)
                //         .offset(y: 2)
                // } else {
                //     Rectangle().fill(Color.clear).frame(width: 30, height: 3).offset(y: 2)
                // }
            }
            .foregroundColor(selectedTab == item ? .appTabBarItemSelectedTint : .appTabBarItemTint)
        }
        .buttonStyle(PlainButtonStyle()) // Убираем стандартное поведение кнопки
    }
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }
}

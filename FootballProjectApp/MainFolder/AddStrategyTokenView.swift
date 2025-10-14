//
//  AddStrategyTokenView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

@available(iOS 15.0, *)
struct AddStrategyTokenView: View {
    @Environment(\.dismiss) var dismiss
    var onAddToken: (String, Color) -> Void // Передаем номер и цвет

    @State private var tokenNumber: String = ""
    @State private var selectedColor: Color = Color.tokenColorBlueDark // Цвет по умолчанию

    // Предопределенные цвета для выбора (можно заменить на ColorPicker)
    let predefinedTokenColors: [Color] = [
        .tokenColorBlueDark, .tokenColorBlueLight, .tokenColorRed, .tokenColorYellow,
        .green, .orange, .purple, .pink
    ]
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        NavigationView { // Используем NavigationView для заголовка и кнопки Cancel
            ZStack {
                Color.appBackgroundDark.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Add Player Token")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.appTextWhite)
                        .padding(.top, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Token Number")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.appSectionHeaderText)
                        
                        TextField("E.g., 7, 10", text: $tokenNumber)
                            .keyboardType(.numberPad) // Или .default, если могут быть буквы
                            .foregroundColor(.appTextWhite)
                            .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                            .background(Color.appTextFieldBackground)
                            .cornerRadius(8)
                    }
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Token Color")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.appSectionHeaderText)
                        
                        // Простой выбор цвета из предопределенных
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(predefinedTokenColors, id: \.self) { color in
                                    Circle()
                                        .fill(color)
                                        .frame(width: 35, height: 35)
                                        .overlay(
                                            Circle()
                                                .stroke(selectedColor == color ? Color.appBlueAccent : Color.clear, lineWidth: 3)
                                        )
                                        .onTapGesture {
                                            selectedColor = color
                                        }
                                }
                            }
                            .padding(.horizontal, 5)
                            .padding(.vertical, 10)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()

                    Button {
                        if !tokenNumber.isEmpty {
                            onAddToken(tokenNumber, selectedColor)
                            dismiss()
                        }
                    } label: {
                        Text("Add Token")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.appButtonText)
                            .frame(height: 52)
                            .frame(maxWidth: .infinity)
                            .background(Color.appBlueAccent)
                            .cornerRadius(12)
                    }
                    .disabled(tokenNumber.isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 5 : 20)
                }
            }
            .navigationBarHidden(true) // Скрываем стандартный бар, так как рисуем свой контент
            // Вместо NavigationView можно было бы сделать кастомный заголовок и кнопку отмены,
            // если не нужна функциональность "Back" NavigationView в более сложных сценариях.
            // Но для модального окна это нормально.
            // Для кнопки "Cancel" - можно добавить ее в VStack
            .overlay(alignment: .topTrailing) {
                 Button { dismiss() } label: {
                     Image(systemName: "xmark.circle.fill")
                         .font(.title2)
                         .foregroundColor(Color.appTextWhite.opacity(0.7))
                         .padding()
                 }
            }
        }
    }
}

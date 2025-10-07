//
//  Onboarding.swift
//  FootballTrainer
//
//  Created by D K on 02.06.2025.
//

import Foundation
import SwiftUI

struct OnboardingStep: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let subtitle: String
}

// Данные для страниц онбординга
let onboardingSteps: [OnboardingStep] = [
    OnboardingStep(imageName: "onboarding_image_1", // Убедитесь, что это имя есть в Assets
                   title: "Welcome!",
                   subtitle: "Your Football Companion App."),
    OnboardingStep(imageName: "onboarding_image_2", // Убедитесь, что это имя есть в Assets
                   title: "Plan & Organize",
                   subtitle: "Manage your team & schedule."),
    OnboardingStep(imageName: "onboarding_image_3", // Убедитесь, что это имя есть в Assets
                   title: "Tactics & Drills",
                   subtitle: "Visualize plays & learn exercises.")
]

import SwiftUI

struct OnboardingPageContentView: View {
    let step: OnboardingStep

    // Размеры для контейнера изображения, чтобы сохранить пропорции и отступы
    private var imageContainerWidth: CGFloat {
        UIScreen.main.bounds.width * 0.8 // 80% ширины экрана
    }
    private var imageContainerHeight: CGFloat {
        // Поддерживаем примерное соотношение сторон как на скриншоте (ближе к 4:3 или 5:4 вертикально)
        // Можно настроить более точно, если известны пропорции картинок
        imageContainerWidth * 1.1 // Высота чуть больше ширины для портретной ориентации
    }
    private let imagePadding: CGFloat = 3
    private let imageCornerRadius: CGFloat = 18 // Внутренний радиус для самого изображения
    private let containerCornerRadius: CGFloat = 22 // Внешний радиус для рамки контейнера

    var body: some View {
        VStack(spacing: 0) {
            Spacer() // Отодвигает контент от верхнего края страницы TabView

            // Контейнер с изображением
            Image(step.imageName)
                .resizable()
                .scaledToFill() // Заполняет фрейм, может обрезать края для сохранения пропорций
                .frame(width: imageContainerWidth - (imagePadding * 2), height: imageContainerHeight - (imagePadding * 2))
                .clipShape(RoundedRectangle(cornerRadius: imageCornerRadius))
                .padding(imagePadding) // Отступ между изображением и рамкой
                .overlay( // Рамка вокруг изображения
                    RoundedRectangle(cornerRadius: containerCornerRadius)
                        .stroke(Color.appImageBorder, lineWidth: 2)
                )
                .frame(width: imageContainerWidth, height: imageContainerHeight) // Финальный размер контейнера
                .padding(.bottom, 35) // Отступ после изображения

            // Текстовый контент
            Text(step.title)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.appTextWhite)
                .padding(.bottom, 10)

            Text(step.subtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.appTextSubtle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40) // Горизонтальные отступы для текста

            Spacer() // Отодвигает контент от нижнего края TabView страницы
            Spacer() // Дополнительный Spacer для смещения контента чуть выше центра
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Занимает всю страницу TabView
    }
}

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0

    @Environment(\.dismiss) var dismiss
    
    private let steps = onboardingSteps
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("Onboarding")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.appTextWhite.opacity(0.6))
                    Spacer()
                    Button("Skip") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.appBlueAccent)
                }
                .padding(.horizontal, 24)
                .padding(.top, keyWindowSafeAreaInsets.top > 0 ? keyWindowSafeAreaInsets.top + 5 : 20)

                // TabView для страниц
                TabView(selection: $currentPage) {
                    ForEach(steps.indices, id: \.self) { index in
                        OnboardingPageContentView(step: steps[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .padding(.top, 10)

                HStack(spacing: 10) {
                    ForEach(steps.indices, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.appDotActive : Color.appDotInactive)
                            .frame(width: 8, height: 8)
                            .animation(.spring(), value: currentPage == index)
                    }
                }
                .padding(.vertical, 25)

                Button(action: {
                    if currentPage < steps.count - 1 {
                        withAnimation(.easeInOut) {
                            currentPage += 1
                        }
                    } else {
                        dismiss()
                    }
                }) {
                    Text(currentPage == steps.count - 1 ? "Start" : "Next")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.appButtonText)
                        .frame(height: 52)
                        .frame(maxWidth: .infinity)
                        .background(Color.appBlueAccent)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 5 : 20)
            }
        }
    }
}

extension UIEdgeInsets {
    var swiftUI: EdgeInsets {
        EdgeInsets(top: top, leading: left, bottom: bottom, trailing: right)
    }
}

struct OnboardingContainerView_Previews: PreviewProvider { // Используйте для предпросмотра
    static var previews: some View {
        OnboardingView()
    }
}

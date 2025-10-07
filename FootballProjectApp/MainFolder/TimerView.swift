//
//  TimerView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct TimerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: TimerViewModel
    
    let drillName: String? // Для отображения названия упражнения

    init(durationSeconds: Int, drillName: String?) {
        _viewModel = StateObject(wrappedValue: TimerViewModel(durationSeconds: durationSeconds))
        self.drillName = drillName
    }
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack {
                // --- Custom Navigation Bar / Close Button ---
                HStack {
                    if let name = drillName, !name.isEmpty {
                        Text(name)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.appTextWhite)
                            .lineLimit(1)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.appTextWhite)
                            .padding(12)
                            .background(Color.appTextWhite.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, keyWindowSafeAreaInsets.top > 0 ? keyWindowSafeAreaInsets.top + 5 : 20)
                .frame(height: 56)
                
                Spacer()

                // --- Timer Display ---
                ZStack {
                    Circle()
                        .stroke(lineWidth: 15)
                        .foregroundColor(Color.appTimerProgressBackground)
                        .frame(width: 250, height: 250)

                    Circle()
                        .trim(from: 0.0, to: CGFloat(min(viewModel.progress, 1.0)))
                        .stroke(style: StrokeStyle(lineWidth: 15, lineCap: .round, lineJoin: .round))
                        .foregroundColor(Color.appTimerProgressForeground)
                        .rotationEffect(Angle(degrees: 270.0)) // Начинаем сверху
                        .animation(.linear(duration: 0.5), value: viewModel.progress) // Плавная анимация прогресса
                        .frame(width: 250, height: 250)

                    Text(viewModel.timeString)
                        .font(.system(size: 60, weight: .bold, design: .monospaced))
                        .foregroundColor(.appTimerText)
                }
                
                if viewModel.isCompleted {
                    Text("Time's Up!")
                        .font(.title2)
                        .foregroundColor(.appBlueAccent)
                        .padding(.top, 20)
                }

                Spacer()

                // --- Timer Controls ---
                HStack(spacing: 30) {
                    // Reset Button
                    Button {
                        viewModel.resetTimer()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.appTimerResetButtonTint)
                            .frame(width: 70, height: 70)
                            .background(Color.appTimerControlButtonBackground)
                            .clipShape(Circle())
                    }
                    .disabled(viewModel.timeRemaining == viewModel.initialDuration && !viewModel.isActive && !viewModel.isCompleted) // Деактивируем, если уже сброшен

                    // Start/Pause Button
                    Button {
                        if viewModel.isActive {
                            viewModel.pauseTimer()
                        } else {
                            viewModel.startTimer()
                        }
                    } label: {
                        Image(systemName: viewModel.isActive ? "pause.fill" : "play.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.appTimerControlButtonForeground)
                            .frame(width: 90, height: 90)
                            .background(Color.appBlueAccent)
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 30 : 50)
            }
        }
        .onDisappear {
            // Останавливаем таймер, если пользователь закрывает экран (например, свайпом)
            // viewModel.pauseTimer() // Или viewModel.stopTimer() если нужно полное прекращение
        }
    }
}

// MARK: - Preview
struct TimerView_Previews: PreviewProvider {
    static var previews: some View {
        TimerView(durationSeconds: 10, drillName: "Passing Triangle Drill") // 10 секунд для теста
            .preferredColorScheme(.dark)
        
        TimerView(durationSeconds: 60 * 15, drillName: "Long Drill Name to Test Text Truncation") // 15 минут
            .preferredColorScheme(.dark)
    }
}

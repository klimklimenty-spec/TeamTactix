//
//  TimerViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import Combine
import AVFoundation // Для звукового сигнала

class TimerViewModel: ObservableObject {
    @Published var timeRemaining: Int // В секундах
    @Published var progress: Double = 1.0
    @Published var isActive: Bool = false
    @Published var isCompleted: Bool = false

     var initialDuration: Int
     var timer: AnyCancellable?
     var audioPlayer: AVAudioPlayer?

    init(durationSeconds: Int) {
        self.initialDuration = max(1, durationSeconds) // Минимум 1 секунда
        self.timeRemaining = self.initialDuration
        prepareSound()
    }

    deinit {
        stopTimer()
    }

    func startTimer() {
        guard !isActive else { return }
        if isCompleted { // Если таймер завершен, сбрасываем его перед стартом
            resetTimer()
        }
        isActive = true
        isCompleted = false
        progress = Double(timeRemaining) / Double(initialDuration) // Обновляем прогресс при старте

        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, self.isActive else { return }

                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                    self.progress = Double(self.timeRemaining) / Double(self.initialDuration)
                } else {
                    self.timerCompleted()
                }
            }
    }

    func pauseTimer() {
        isActive = false
        timer?.cancel()
    }

    func resetTimer() {
        stopTimer()
        timeRemaining = initialDuration
        progress = 1.0
        isActive = false
        isCompleted = false
    }

    private func stopTimer() {
        isActive = false
        timer?.cancel()
        timer = nil
    }
    
    private func timerCompleted() {
        stopTimer()
        isCompleted = true
        playSound()
        // Здесь можно добавить вибрацию или другие уведомления
    }

    // Форматирование времени для отображения
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - Sound
    private func prepareSound() {
        guard let soundURL = Bundle.main.url(forResource: "timer_finish_sound", withExtension: "wav") else { // Замените "timer_finish_sound.wav" на ваш файл
            print("Timer sound file not found.")
            return
        }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.prepareToPlay()
        } catch {
            print("Could not load timer sound file: \(error)")
        }
    }

    private func playSound() {
        audioPlayer?.play()
    }
}

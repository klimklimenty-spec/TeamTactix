//
//  SettingsViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import StoreKit // Для Rate This App
import RealmSwift // Для Delete All Data

class SettingsViewModel: ObservableObject {
    @Published var showDeleteConfirmation: Bool = false
    @Published var showPrivacyPolicySheet: Bool = false // Для отображения Privacy Policy в sheet

    var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "N/A"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "N/A"
        return "Version: \(version) (\(build))"
    }

    // MARK: - Actions

    func rateApp() {
        // Запрашивает системное окно оценки (доступно с iOS 10.3+, на iOS 14+ более гибкое)
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        } else {
            // Фоллбэк: открыть страницу приложения в App Store (замените YOUR_APP_ID)
            // Это сработает только если приложение уже в App Store.
            // Для тестирования можно использовать ID другого приложения.
            // guard let url = URL(string: "itms-apps://itunes.apple.com/app/idYOUR_APP_ID?action=write-review") else { return }
            // UIApplication.shared.open(url)
            print("Could not find active scene to request review or App ID not set.")
        }
    }

    func shareApp(items: [Any]) {
        // Системное меню "Поделиться"
        // Реализация будет во View с использованием UIActivityViewController
        // ViewModel может подготовить items, если это не просто статичная ссылка.
    }

    func openPrivacyPolicy() {
        // 1. Открыть URL (если политика на веб-странице)
        // guard let url = URL(string: "https://www.yourwebsite.com/privacy-policy") else { return }
        // UIApplication.shared.open(url)

        // 2. Или показать локальный текстовый экран (управляется через @Published var)
        showPrivacyPolicySheet = true
        print("Attempting to show privacy policy sheet.")
    }

    func deleteAllData(completion: @escaping (Bool) -> Void) {
        guard let realm = RealmManager.shared.getRealmInstance() else {
            print("Realm not initialized. Cannot delete data.")
            completion(false)
            return
        }
        
        do {
            try realm.write {
                realm.deleteAll() // Удаляет ВСЕ объекты из Realm файла по умолчанию
            }
            // Также можно сбросить AppStorage, если нужно
            // UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
            // UserDefaults.standard.synchronize()
            // Например, сброс онбординга:
            // @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false (это не сработает здесь)
            // Нужно будет получить доступ к AppStorage иначе или передать замыкание
            UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding") // Пример сброса

            print("All data deleted successfully.")
            completion(true)
        } catch {
            print("Error deleting all data: \(error)")
            completion(false)
        }
    }
}

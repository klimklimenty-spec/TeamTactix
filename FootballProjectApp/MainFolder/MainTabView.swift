//
//  MainTabView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: TabBarItem = .team // Начальная вкладка
    @State private var isShown = false
    
    // Для скрытия системного TabBar
    init() {
        UITabBar.appearance().isHidden = true
    }

    var body: some View {
        ZStack(alignment: .bottom) { // Выравнивание TabBar по низу
            // Контент вкладок
            Group {
                switch selectedTab {
                case .team:
                    TeamView()
                case .strategy:
                    StrategyBoardView()
                case .drills:
                    DrillLibraryView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // Растягиваем контент на весь экран

            // Кастомный TabBar
            CustomTabBarView(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom) // Чтобы TabBar не поднимался с клавиатурой
        .onAppear {
            RealmManager.shared.populateInitialDrillsIfNeeded()
            if !UserDefaults.standard.bool(forKey: "onboarding") {
                UserDefaults.standard.set(true, forKey: "onboarding")
                isShown.toggle()
            }
        }
        .fullScreenCover(isPresented: $isShown) {
            OnboardingView()
        }
    }
}

// MARK: - Preview
struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .preferredColorScheme(.dark)
    }
}

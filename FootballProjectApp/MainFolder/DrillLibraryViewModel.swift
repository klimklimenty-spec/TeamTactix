//
//  DrillLibraryViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import RealmSwift
import Combine

class DrillLibraryViewModel: ObservableObject {
    @Published var allDrills: [DrillObject] = []
    @Published var filteredDrills: [DrillObject] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: DrillCategory = .warmUps // Категория по умолчанию

    private var realm: Realm?
    private var drillNotificationToken: NotificationToken?
    private var cancellables = Set<AnyCancellable>()

    let categories: [DrillCategory] = DrillCategory.allCases

    init(realmInstance: Realm? = RealmManager.shared.getRealmInstance()) {
        self.realm = realmInstance
        setupObservers()
        fetchDrills() // Первоначальная загрузка

        // Наблюдение за изменениями searchText и selectedCategory для фильтрации
        Publishers.CombineLatest($searchText, $selectedCategory)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main) // Небольшая задержка для поиска
            .sink { [weak self] (searchText, category) in
                self?.filterDrills()
            }
            .store(in: &cancellables)
    }

    deinit {
        drillNotificationToken?.invalidate()
    }

    private func setupObservers() {
        guard let realm = realm else { return }
        let results = realm.objects(DrillObject.self)
        drillNotificationToken = results.observe { [weak self] (changes: RealmCollectionChange) in
            guard let self = self else { return }
            switch changes {
            case .initial, .update:
                self.fetchDrills() // Перезагружаем и фильтруем при изменениях
            case .error(let error):
                print("Error observing drill changes: \(error)")
            }
        }
    }

    func fetchDrills() {
        guard let realm = realm else { return }
        self.allDrills = Array(realm.objects(DrillObject.self).sorted(byKeyPath: "name"))
        filterDrills() // Применяем текущие фильтры после загрузки
    }

    private func filterDrills() {
        var drillsToFilter = allDrills

        // Фильтр по категории
        // if selectedCategory != .all { // Если бы у нас была категория "All"
        drillsToFilter = drillsToFilter.filter { $0.category == selectedCategory }
        // }

        // Фильтр по тексту поиска
        if !searchText.isEmpty {
            let lowercasedSearchText = searchText.lowercased()
            drillsToFilter = drillsToFilter.filter { drill in
                drill.name.lowercased().contains(lowercasedSearchText) ||
                drill.shortDescription.lowercased().contains(lowercasedSearchText) ||
                drill.detailedDescription.lowercased().contains(lowercasedSearchText)
            }
        }
        self.filteredDrills = drillsToFilter
    }
    
    func selectCategory(_ category: DrillCategory) {
        self.selectedCategory = category
        // filterDrills() // Уже вызывается через CombineLatest
    }
}

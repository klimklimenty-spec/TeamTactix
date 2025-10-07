//
//  TeamViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI
import RealmSwift
import Combine

class TeamViewModel: ObservableObject {
    @Published var players: [PlayerObject] = []
    @Published var groupedTrainings: [ScheduledTrainingsGroup] = []
    @Published var isLoadingPlayers: Bool = false
    @Published var isLoadingTrainings: Bool = false
    

    private var realm: Realm?
    private var playerNotificationToken: NotificationToken?
    private var trainingNotificationToken: NotificationToken?

    init(realmInstance: Realm? = RealmManager.shared.getRealmInstance()) {
        self.realm = realmInstance
        fetchPlayers()
        fetchTrainings()
        setupObservers()
    }

    deinit {
        playerNotificationToken?.invalidate()
        trainingNotificationToken?.invalidate()
    }

    func fetchPlayers() {
        guard let realm = realm else { return }
        isLoadingPlayers = true
        let results = realm.objects(PlayerObject.self).sorted(byKeyPath: "name", ascending: true)
        self.players = Array(results) // Преобразуем Results в Array для @Published
        isLoadingPlayers = false
    }

    func fetchTrainings() {
        guard let realm = realm else { return }
        isLoadingTrainings = true
        let calendar = Calendar.current
        
        // Загружаем все тренировки, отсортированные по дате
        let allTrainingsResults = realm.objects(TrainingSessionObject.self)
                                      .sorted(byKeyPath: "eventDateTime", ascending: true)
        
        // Фильтруем только будущие или сегодняшние тренировки
        let upcomingTrainingsArray = allTrainingsResults.filter { $0.eventDateTime >= calendar.startOfDay(for: Date()) }
        
        // Группировка
        // Чтобы избежать ошибки "compiler is unable to type-check", разобьем выражение
        let groupedDictionary: [Date: [TrainingSessionObject]] = Dictionary(grouping: upcomingTrainingsArray) { training -> Date in
            return calendar.startOfDay(for: training.eventDateTime)
        }
        
        let mappedGroups: [ScheduledTrainingsGroup] = groupedDictionary.map { (dateKey, trainingsOnDateValue) -> ScheduledTrainingsGroup in
            return ScheduledTrainingsGroup(
                id: dateKey,
                date: dateKey,
                relativeDateString: DateHelpers.getRelativeDateString(for: dateKey),
                trainings: trainingsOnDateValue.sorted(by: { $0.eventDateTime < $1.eventDateTime }) // Сортируем тренировки внутри дня
            )
        }
        
        self.groupedTrainings = mappedGroups.sorted(by: { $0.date < $1.date })
        isLoadingTrainings = false
    }

    private func setupObservers() {
        guard let realm = realm else { return }

        // Наблюдатель для игроков
        let playerResults = realm.objects(PlayerObject.self)
        playerNotificationToken = playerResults.observe { [weak self] (changes: RealmCollectionChange) in
            guard let self = self else { return }
            switch changes {
            case .initial, .update:
                self.fetchPlayers() // Перезагружаем данные при изменениях
            case .error(let error):
                print("Error observing player changes: \(error)")
            }
        }

        // Наблюдатель для тренировок
        let trainingResults = realm.objects(TrainingSessionObject.self)
        trainingNotificationToken = trainingResults.observe { [weak self] (changes: RealmCollectionChange) in
            guard let self = self else { return }
            switch changes {
            case .initial, .update:
                self.fetchTrainings() // Перезагружаем данные при изменениях
            case .error(let error):
                print("Error observing training changes: \(error)")
            }
        }
    }
    
    func deletePlayer(player: PlayerObject) {
        // Используем ID для удаления, так как объект может быть невалидным после удаления
        // или если он не управляется текущим экземпляром Realm (хотя здесь он должен быть)
        let playerId = player._id
        if RealmManager.shared.deletePlayer(withId: playerId) {
            // Данные обновятся через notification token,
            // но можно и вручную вызвать fetchPlayers() для немедленного эффекта, если нужно
            // fetchPlayers() // Раскомментировать, если обновление через токен медленное
        } else {
            print("Failed to delete player from ViewModel.")
            // Обработка ошибки (например, показать alert)
        }
    }
}

//
//  TrainingDetailsViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import RealmSwift
import Combine

class TrainingDetailsViewModel: ObservableObject {
    @Published var trainingSession: TrainingSessionObject?
    @Published var allPlayers: [PlayerObject] = []
    
    // Ключ - PlayerObject._id, Значение - isPresent (Bool)
    @Published var attendanceStatus: [ObjectId: Bool] = [:]
    @Published var notes: String = ""
    
    @Published var showAlert = false
    @Published var alertMessage = ""

    private var realm: Realm?
    private let trainingSessionId: ObjectId
    private var trainingNotificationToken: NotificationToken?
    private var playerNotificationToken: NotificationToken?

    init(trainingSessionId: ObjectId, realmInstance: Realm? = RealmManager.shared.getRealmInstance()) {
        self.trainingSessionId = trainingSessionId
        self.realm = realmInstance
        loadTrainingSession()
        loadAllPlayers()
        setupObservers()
    }

    deinit {
        trainingNotificationToken?.invalidate()
        playerNotificationToken?.invalidate()
    }

    private func loadTrainingSession() {
        guard let realm = realm else { return }
        self.trainingSession = realm.object(ofType: TrainingSessionObject.self, forPrimaryKey: trainingSessionId)
        self.notes = trainingSession?.notes ?? ""
        updateAttendanceFromTrainingSession()
    }

    private func loadAllPlayers() {
        guard let realm = realm else { return }
        self.allPlayers = Array(realm.objects(PlayerObject.self).sorted(byKeyPath: "name"))
        // Инициализируем attendanceStatus для всех игроков, если их еще нет в trainingSession
        updateAttendanceFromTrainingSession()
    }
    
    private func updateAttendanceFromTrainingSession() {
        guard let session = self.trainingSession else { return }
        
        var newAttendance: [ObjectId: Bool] = [:]
        // Сначала заполняем на основе существующих записей
        for record in session.attendanceRecords {
            if let player = record.player {
                newAttendance[player._id] = record.isPresent
            }
        }
        
        // Затем для всех игроков, которых нет в записях, ставим false (отсутствует)
        for player in self.allPlayers {
            if newAttendance[player._id] == nil {
                newAttendance[player._id] = false
            }
        }
        self.attendanceStatus = newAttendance
    }

    private func setupObservers() {
        guard let realm = realm else { return }

        // Наблюдатель для конкретной тренировки
        if let trainingToObserve = realm.object(ofType: TrainingSessionObject.self, forPrimaryKey: trainingSessionId) {
            trainingNotificationToken = trainingToObserve.observe { [weak self] change in
                guard let self = self else { return }
                switch change {
                case .change(_, _): // (object, properties)
                    self.loadTrainingSession() // Перезагружаем данные тренировки
                case .deleted:
                    self.trainingSession = nil // Тренировка была удалена
                case .error(let error):
                    print("Error observing training session: \(error)")
                }
            }
        }
        
        // Наблюдатель за всеми игроками (если вдруг игрок добавится/удалится, пока экран открыт)
        let playerResults = realm.objects(PlayerObject.self)
        playerNotificationToken = playerResults.observe { [weak self] (changes: RealmCollectionChange) in
            guard let self = self else { return }
            switch changes {
            case .initial, .update:
                self.loadAllPlayers()
            case .error(let error):
                print("Error observing all players: \(error)")
            }
        }
    }

    func saveChanges() {
        guard let trainingId = trainingSession?._id else {
            alertMessage = "Error: Training session not found."
            showAlert = true
            return
        }

        let notesSuccess = RealmManager.shared.updateTrainingNotes(trainingId: trainingId, notes: self.notes)
        let attendanceSuccess = RealmManager.shared.updateAttendance(trainingId: trainingId, attendanceData: self.attendanceStatus)

        if notesSuccess && attendanceSuccess {
            alertMessage = "Changes saved successfully!"
        } else {
            alertMessage = "Failed to save some changes."
            // Можно добавить более детальную информацию об ошибке
        }
        showAlert = true
    }

    func deleteTraining() -> Bool {
        guard let trainingId = trainingSession?._id else {
            alertMessage = "Error: Training session not found for deletion."
            showAlert = true
            return false
        }
        if RealmManager.shared.deleteTraining(withId: trainingId) {
            // ViewModel больше не будет иметь trainingSession из-за токена,
            // View должна будет отреагировать на это (например, dismiss).
            return true
        } else {
            alertMessage = "Failed to delete training."
            showAlert = true
            return false
        }
    }
}

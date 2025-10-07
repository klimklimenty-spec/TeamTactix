//
//  AddEditDrillViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import RealmSwift // Для DrillObject и DrillCategory
import Combine

class AddEditDrillViewModel: ObservableObject {
    @Published var drillName: String = ""
    @Published var selectedCategory: DrillCategory = .ballControl // Категория по умолчанию
    @Published var durationMinutesText: String = "15" // Текст для TextField
    @Published var repetitions: String = ""
    @Published var detailedDescription: String = ""
    // @Published var selectedImage: UIImage? = nil // Если будем добавлять выбор картинки
    // @Published var imageNameForDisplay: String? = nil // Для отображения текущей картинки при редактировании

    @Published var showAlert: Bool = false
    @Published var alertTitle: String = ""
    @Published var alertMessage: String = ""

    let categories: [DrillCategory] = DrillCategory.allCases.filter { $0 != .goalkeeping } // Пример: исключаем одну категорию

    private var existingDrillId: ObjectId? // ID для режима редактирования
    var isEditing: Bool { existingDrillId != nil }
    var navigationTitle: String { isEditing ? "Edit Drill" : "Add New Drill" }

    init(drillToEdit: DrillObject? = nil) {
        if let drill = drillToEdit {
            self.existingDrillId = drill._id
            self.drillName = drill.name
            self.selectedCategory = drill.category
            self.durationMinutesText = "\(drill.durationMinutes)"
            self.repetitions = drill.repetitions ?? ""
            self.detailedDescription = drill.detailedDescription
            // self.imageNameForDisplay = drill.imageName // Если есть картинки
        }
    }

    func saveDrill() {
        guard validateInputs() else { return }

        let duration = Int(durationMinutesText) ?? 15 // Значение по умолчанию, если конвертация не удалась

        let drill = DrillObject()
        if let existingId = existingDrillId {
            drill._id = existingId // Присваиваем существующий ID для обновления
        }
        // else: новый ObjectId будет сгенерирован автоматически

        drill.name = drillName.trimmingCharacters(in: .whitespacesAndNewlines)
        drill.category = selectedCategory
        drill.durationMinutes = duration
        drill.repetitions = repetitions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : repetitions.trimmingCharacters(in: .whitespacesAndNewlines)
        drill.detailedDescription = detailedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        drill.isCustom = true // Всегда true для созданных/отредактированных пользователем
         drill.imageName = "customDrillImage"
        if !isEditing { // Устанавливаем дату создания только для новых
             drill.createdAt = Date()
        }


        if RealmManager.shared.addDrill(drillData: drill) {
            alertTitle = "Success"
            alertMessage = isEditing ? "Drill updated successfully!" : "Drill added successfully!"
            showAlert = true
            // Здесь можно использовать замыкание для dismiss, если View передаст его
        } else {
            alertTitle = "Error"
            alertMessage = "Failed to save drill. Please try again."
            showAlert = true
        }
    }

    private func validateInputs() -> Bool {
        if drillName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            alertTitle = "Validation Error"
            alertMessage = "Drill name cannot be empty."
            showAlert = true
            return false
        }
        if detailedDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            alertTitle = "Validation Error"
            alertMessage = "Detailed description cannot be empty."
            showAlert = true
            return false
        }
        if let duration = Int(durationMinutesText), duration <= 0 {
            alertTitle = "Validation Error"
            alertMessage = "Duration must be a positive number."
            showAlert = true
            return false
        }
        if Int(durationMinutesText) == nil && !durationMinutesText.isEmpty {
            alertTitle = "Validation Error"
            alertMessage = "Duration must be a valid number."
            showAlert = true
            return false
        }
        return true
    }
}

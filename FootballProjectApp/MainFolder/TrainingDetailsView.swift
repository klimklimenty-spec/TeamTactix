//
//  TrainingDetailsView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import RealmSwift

struct TrainingDetailsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: TrainingDetailsViewModel
    
    @State private var showDeleteConfirmation = false

    init(trainingSessionId: ObjectId) {
        _viewModel = StateObject(wrappedValue: TrainingDetailsViewModel(trainingSessionId: trainingSessionId))
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy" // "Tuesday, May 28, 2024"
        return formatter
    }

    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        // Используем eventDateTime и durationMinutes для отображения времени
        // DateHelpers.formatTrainingTime(start: training.eventDateTime, durationMinutes: training.durationMinutes)
        formatter.dateFormat = "HH:mm" // Для начала и конца
        return formatter
    }
    
    private func formatTrainingTimeRange() -> String {
        guard let training = viewModel.trainingSession else { return "N/A" }
        return DateHelpers.formatTrainingTime(start: training.eventDateTime, durationMinutes: training.durationMinutes)
    }
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            if let training = viewModel.trainingSession {
                VStack(spacing: 0) {
                    // --- Custom Navigation Bar ---
                    customNavBar(title: training.title)
                        .padding(.bottom, 20)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            // --- Date & Time ---
                            trainingInfoHeader(training: training)

                            // --- Attendance Section ---
                            attendanceSection()

                            // --- Notes Section ---
                            notesSection()
                            
                            Spacer() // Занимает оставшееся место перед кнопками
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // --- Buttons ---
                    actionButtons()
                        .padding(.horizontal, 20)
                        .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 10 : 20)
                        .padding(.top, 10)

                }
            } else {
                // Если тренировка была удалена или не найдена
                VStack {
                    Text("Training not found or has been deleted.")
                        .foregroundColor(.appTextSubtle)
                    Button("Go Back") {
                        dismiss()
                    }
                    .padding(.top)
                    .buttonStyle(.borderedProminent)
                    .tint(.appBlueAccent)
                }
            }
        }
        .alert(isPresented: $viewModel.showAlert) {
            Alert(title: Text("Info"), message: Text(viewModel.alertMessage), dismissButton: .default(Text("OK")))
        }
        .confirmationDialog("Delete Training", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete Training", role: .destructive) {
                if viewModel.deleteTraining() {
                    dismiss() // Закрываем экран после успешного удаления
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete this training? This action cannot be undone.")
        }
        .onChange(of: viewModel.trainingSession) { newValue in
            // Если viewModel.trainingSession становится nil (например, из-за удаления), закрываем экран
            if newValue == nil {
                dismiss()
            }
        }
    }

    @ViewBuilder
    private func customNavBar(title: String) -> some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appTextWhite)
            }
            Spacer()
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.appTextWhite)
                .lineLimit(1)
            Spacer()
            Image(systemName: "arrow.left").opacity(0) // Placeholder
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(height: 56)
    }

    @ViewBuilder
    private func trainingInfoHeader(training: TrainingSessionObject) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.appBlueAccent)
                Text(dateFormatter.string(from: training.eventDateTime))
                    .foregroundColor(.appTextWhite)
            }
            HStack {
                Image(systemName: "clock")
                    .foregroundColor(.appBlueAccent)
                Text(formatTrainingTimeRange())
                    .foregroundColor(.appTextWhite)
            }
        }
        .font(.system(size: 16))
    }

    @ViewBuilder
    private func attendanceSection() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Attendance")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appSectionTitleColor)
                .padding(.bottom, 5)

            if viewModel.allPlayers.isEmpty {
                Text("No players in your team roster yet.")
                    .foregroundColor(.appTextSubtle)
                    .padding(.vertical)
            } else {
                ForEach(viewModel.allPlayers) { player in
                    playerAttendanceRow(player: player)
                    Divider().background(Color.appTextWhite.opacity(0.1))
                }
            }
        }
    }

    @ViewBuilder
    private func playerAttendanceRow(player: PlayerObject) -> some View {
        HStack {
            // Аватар
            Group {
                if let photoData = player.photoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(Color.appPlayerPlaceholderIconColor.opacity(0.5))
                }
            }

            VStack(alignment: .leading) {
                Text(player.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.appTextWhite)
                Text(player.position.rawValue)
                    .font(.system(size: 13))
                    .foregroundColor(.appTextSubtle)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { viewModel.attendanceStatus[player._id] ?? false },
                set: { newValue in viewModel.attendanceStatus[player._id] = newValue }
            ))
            .labelsHidden()
            .toggleStyle(SwitchToggleStyle(tint: .appBlueAccent))
            // .frame(width: 50) // Чтобы не растягивался сильно
        }
        .padding(.vertical, 8)
        // .background(Color.appPlayerRowBackground) // Если нужен фон для каждой строки
        // .cornerRadius(8)
    }

    @ViewBuilder
    private func notesSection() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Notes")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appSectionTitleColor)

            TextEditor(text: $viewModel.notes)
                .frame(height: 150)
                .scrollContentBackground(.hidden) // Для iOS 16+ чтобы убрать стандартный фон
                .background(Color.appNotesTextEditorBackground)
                .foregroundColor(.appTextWhite)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.appTextFieldBackground.opacity(0.5), lineWidth: 1) // Как у TextField
                )
                .overlay(alignment: .topLeading) {
                     if viewModel.notes.isEmpty {
                         Text("Add your training notes here...")
                             .foregroundColor(.appTextFieldPlaceholder)
                             .padding(.horizontal, 5)
                             .padding(.vertical, 8)
                             .allowsHitTesting(false) // Чтобы не мешало вводу
                     }
                }
        }
    }
    
    @ViewBuilder
    private func actionButtons() -> some View {
        VStack(spacing: 12) {
            Button {
                viewModel.saveChanges()
            } label: {
                HStack {
                    Image(systemName: "tray.and.arrow.down.fill")
                    Text("Save")
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.appButtonText)
                .frame(height: 52)
                .frame(maxWidth: .infinity)
                .background(Color.appBlueAccent)
                .cornerRadius(12)
            }

            Button {
                showDeleteConfirmation = true
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Delete Training")
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.appDeleteButtonText)
                .frame(height: 52)
                .frame(maxWidth: .infinity)
                .background(Color.appDeleteButtonBackground)
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Preview
struct TrainingDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        // Для превью нужен существующий TrainingSessionObject ID.
        // Это сложно сделать без запуска Realm.
        // Можно создать моковый ID или запустить на симуляторе.
        // Пример с моковым ID (не будет работать без реального объекта в Realm):
        TrainingDetailsView(trainingSessionId: ObjectId.generate())
            .preferredColorScheme(.dark)
    }
}

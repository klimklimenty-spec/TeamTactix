//
//  AddEditDrillView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

@available(iOS 15.0, *)
struct AddEditDrillView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: AddEditDrillViewModel

    // Инициализатор для создания нового упражнения
    init() {
        _viewModel = StateObject(wrappedValue: AddEditDrillViewModel())
    }

    // Инициализатор для редактирования существующего упражнения
    init(drillToEdit: DrillObject) {
        _viewModel = StateObject(wrappedValue: AddEditDrillViewModel(drillToEdit: drillToEdit))
    }
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        NavigationView { // Используем NavigationView для заголовка и кнопок
            if #available(iOS 16.0, *) {
                ZStack {
                    Color.appBackgroundDark.ignoresSafeArea()
                    
                    if #available(iOS 16.0, *) {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                // Drill Name
                                textFieldSection(title: "Drill Name*", placeholder: "Enter drill name", text: $viewModel.drillName)
                                
                                // Category
                                categoryPickerSection()
                                
                                // Duration
                                textFieldSection(title: "Duration (minutes)*", placeholder: "e.g., 15", text: $viewModel.durationMinutesText, keyboardType: .numberPad)
                                
                                // Repetitions
                                textFieldSection(title: "Repetitions (optional)", placeholder: "e.g., 10-12 reps", text: $viewModel.repetitions)
                                
                                // Detailed Description
                                descriptionTextEditorSection()
                                
                                // TODO: Image Picker Section (если нужно будет добавлять/менять картинку)
                                
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                            .padding(.bottom, 20)
                        }
                        .scrollIndicators(.hidden)
                        .clipped()
                    } else {
                        // Fallback on earlier versions
                    }
                }
                .navigationTitle(viewModel.navigationTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbarColorScheme(.dark, for: .navigationBar) // Для темного фона бара
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            dismiss()
                        }
                        .foregroundColor(.appBlueAccent)
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            viewModel.saveDrill()
                        }
                        .foregroundColor(.appBlueAccent)
                        .disabled(viewModel.drillName.isEmpty || viewModel.detailedDescription.isEmpty) // Простая проверка
                    }
                }
                .alert(isPresented: $viewModel.showAlert) {
                    Alert(
                        title: Text(viewModel.alertTitle),
                        message: Text(viewModel.alertMessage),
                        dismissButton: .default(Text("OK")) {
                            if viewModel.alertTitle == "Success" {
                                dismiss() // Закрываем окно после успешного сохранения
                            }
                        }
                    )
                }
            } else {
                // Fallback on earlier versions
            }
        }
        .accentColor(.appBlueAccent) // Общий акцентный цвет для NavigationView
    }

    @ViewBuilder
    private func textFieldSection(title: String, placeholder: String, text: Binding<String>, keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appSectionHeaderText)

            TextField("", text: text, prompt: Text(placeholder).foregroundColor(.appTextFieldPlaceholder))
                .keyboardType(keyboardType)
                .foregroundColor(.appTextWhite)
                .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                .background(Color.appTextFieldBackground)
                .cornerRadius(8)
        }
    }
    
    @ViewBuilder
    private func categoryPickerSection() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category*")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appSectionHeaderText)

            HStack {
                Picker("Category", selection: $viewModel.selectedCategory) {
                    ForEach(viewModel.categories) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(.menu)
                .accentColor(.appTextWhite) // Цвет выбранного элемента
                .padding(.leading, -6) // Коррекция внутреннего отступа Picker
                
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(.appPickerChevron)
                    .padding(.trailing, 16)
            }
            .padding(.leading, 16)
            .frame(height: 48)
            .background(Color.appTextFieldBackground)
            .cornerRadius(8)
        }
    }
    
    @ViewBuilder
    private func descriptionTextEditorSection() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Detailed Description*")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appSectionHeaderText)

            if #available(iOS 16.0, *) {
                TextEditor(text: $viewModel.detailedDescription)
                    .frame(minHeight: 150, maxHeight: 300) // Ограничиваем высоту
                    .scrollContentBackground(.hidden)
                    .background(Color.appNotesTextEditorBackground) // Используем такой же фон, как для заметок
                    .foregroundColor(.appTextWhite)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.appTextFieldBackground.opacity(0.5), lineWidth: 1)
                    )
                    .overlay(alignment: .topLeading) {
                        if viewModel.detailedDescription.isEmpty {
                            Text("Include Setup, Execution, Variations...")
                                .foregroundColor(.appTextFieldPlaceholder)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                                .allowsHitTesting(false)
                        }
                    }
            } else {
                // Fallback on earlier versions
            }
        }
    }
}

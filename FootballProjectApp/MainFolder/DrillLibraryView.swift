//
//  DrillLibraryView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct DrillLibraryView: View {
    @StateObject private var viewModel = DrillLibraryViewModel()
    @State private var showingAddDrillSheet = false // Для модального окна добавления упражнения
    @State private var selectedDrillForDetails: DrillObject? = nil // Для навигации к деталям

    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    // Настройки для сетки
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16) // Одна колонка для вертикального списка
        // Для двух колонок:
        // GridItem(.flexible(), spacing: 16),
        // GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack(spacing: 0) {
                // --- Top Bar (Заголовок и кнопка "+") ---
                drillLibraryHeader()
                    .padding(.bottom, 15)

                // --- Segmented Control ---
                CustomSegmentedControl(
                    selectedCategory: $viewModel.selectedCategory,
                    categories: viewModel.categories,
                    onSelectCategory: { category in
                        viewModel.selectCategory(category)
                    }
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 15)

                // --- Search Bar ---
                searchBar()
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)

                // --- Drills List / Grid ---
                ScrollView {
                    if viewModel.filteredDrills.isEmpty && !viewModel.searchText.isEmpty {
                         noSearchResultsView()
                            .padding(.top, 30)
                    } else if viewModel.filteredDrills.isEmpty && viewModel.allDrills.contains(where: { $0.category == viewModel.selectedCategory }) {
                        // Категория выбрана, но в ней (пока) нет упражнений или они отфильтрованы поиском
                        noDrillsInCategoryView(category: viewModel.selectedCategory)
                            .padding(.top, 30)
                    } else if viewModel.filteredDrills.isEmpty && viewModel.searchText.isEmpty {
                        // Если вообще нет упражнений в этой категории (даже без поиска)
                         noDrillsInCategoryView(category: viewModel.selectedCategory)
                            .padding(.top, 30)
                    }
                    else {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(viewModel.filteredDrills) { drill in
                                DrillCardView(drill: drill)
                                    .onTapGesture {
                                        self.selectedDrillForDetails = drill
                                    }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 140) // Отступ снизу для скролла
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .fullScreenCover(item: $selectedDrillForDetails) { drill in
            DrillDetailsView(drill: drill) // Создадим этот View на следующем этапе
        }
        .fullScreenCover(isPresented: $showingAddDrillSheet) {
            AddEditDrillView() // Вызов для создания нового упражнения
        }
    }

    @ViewBuilder
    private func drillLibraryHeader() -> some View {
        HStack {
            Text("Drill Library")
                .font(.system(size: 28, weight: .bold)) // Размер как на скрине
                .foregroundColor(.appTextWhite)
            Spacer()
            Button {
                showingAddDrillSheet = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.appButtonText)
                    .padding(10)
                    .background(Circle().fill(Color.appBlueAccent))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(height: 56)
    }

    @ViewBuilder
    private func searchBar() -> some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.appSearchFieldIcon)
            TextField("Search drills", text: $viewModel.searchText)
                .foregroundColor(.appSearchFieldText)
                .tint(.appBlueAccent) // Цвет курсора
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.appSearchFieldIcon)
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(Color.appSearchFieldBackground)
        .cornerRadius(10)
    }
    
    @ViewBuilder
    private func noSearchResultsView() -> some View {
        VStack(spacing: 10) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.appTextSubtle)
            Text("No drills found for \"\(viewModel.searchText)\"")
                .font(.headline)
                .foregroundColor(.appTextWhite)
            Text("Try searching for something else or check your spelling.")
                .font(.subheadline)
                .foregroundColor(.appTextSubtle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
    
    @ViewBuilder
    private func noDrillsInCategoryView(category: DrillCategory) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "figure.soccer") // Или другая подходящая иконка
                .font(.system(size: 40))
                .foregroundColor(.appTextSubtle)
            Text("No Drills in \(category.rawValue)")
                .font(.headline)
                .foregroundColor(.appTextWhite)
            Text("You can add new drills using the '+' button above.")
                .font(.subheadline)
                .foregroundColor(.appTextSubtle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// DrillObject должен быть Identifiable для ForEach и .fullScreenCover(item:).
// Он уже ObjectKeyIdentifiable, что должно быть достаточно.

// MARK: - Preview
struct DrillLibraryView_Previews: PreviewProvider {
    static var previews: some View {
        // Для превью хорошо бы иметь моковый Realm или ViewModel
        // Либо просто запускать на симуляторе после populateInitialDrillsIfNeeded()
        DrillLibraryView()
            .preferredColorScheme(.dark)
            .onAppear {
                 // Убедитесь, что RealmManager инициализирован для превью, если нужно
                 // RealmManager.shared.populateInitialDrillsIfNeeded() // Может вызвать проблемы в Preview
            }
    }
}

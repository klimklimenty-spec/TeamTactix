//
//  TeamView.swift
//  FootballTrainer
//
//  Created by D K on 02.06.2025.
//

import SwiftUI
import RealmSwift

@available(iOS 16.0, *)
struct TeamView: View {
    @StateObject private var viewModel = TeamViewModel()
    @State private var initialDateForNewTraining: Date? = nil
    
    @State private var showingAddPlayerSheet = false
    @State private var showingAddTrainingSheet = false
    @State private var dateForNewTraining: Date? = nil
    
    @State private var playerToShowOptionsFor: PlayerObject? = nil
    @State private var showingPlayerOptionsDialog = false
    @State private var selectedTrainingIdForDetails: ObjectId? = nil
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }
    
    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Your Team")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.appSectionHeaderColor)
                        .padding(.leading, 20)
                        .padding(.top, 20)
                    
                    TeamRosterSection(viewModel: viewModel, showingAddPlayerSheet: $showingAddPlayerSheet, playerToShowOptionsFor: $playerToShowOptionsFor, showingPlayerOptionsDialog: $showingPlayerOptionsDialog)
                    
                    TrainingScheduleSection(viewModel: viewModel, initialDateForNewTraining: $initialDateForNewTraining, selectedTrainingIdForDetails: $selectedTrainingIdForDetails)
                    
                    Spacer()
                }
                .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom + 20 : 40)
            }
            .scrollIndicators(.hidden)
            .onAppear {
                viewModel.fetchPlayers()
                viewModel.fetchTrainings()
            }
        }
        .fullScreenCover(isPresented: $showingAddPlayerSheet) {
            AddPlayerView()
        }
        .fullScreenCover(item: $initialDateForNewTraining) { dateToInitializeWith in
            AddTrainingView(initialDate: dateToInitializeWith)
        }
        .fullScreenCover(item: $selectedTrainingIdForDetails) { trainingId in
            TrainingDetailsView(trainingSessionId: trainingId)
        }
        .confirmationDialog("Player Options", isPresented: $showingPlayerOptionsDialog, titleVisibility: .visible, presenting: playerToShowOptionsFor) { player in
            Button("Delete \(player.name)", role: .destructive) {
                if let index = viewModel.players.firstIndex(where: { $0.id == player.id }) {
                    viewModel.players.remove(at: index)
                }
                viewModel.players = []
                viewModel.deletePlayer(player: player)
                viewModel.fetchPlayers()
            }
            Button("Cancel", role: .cancel) {}
        } message: { player in
            Text("What would you like to do with \(player.name)?")
        }
    }
}






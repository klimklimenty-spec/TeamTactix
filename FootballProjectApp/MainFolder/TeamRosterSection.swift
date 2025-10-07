//
//  TeamRosterSection.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

struct TeamRosterSection: View {
    @ObservedObject var viewModel: TeamViewModel
    @Binding var showingAddPlayerSheet: Bool
    @Binding var playerToShowOptionsFor: PlayerObject?
    @Binding var showingPlayerOptionsDialog: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Team Roster")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appSectionHeaderColor)
                Spacer()
                Button {
                    showingAddPlayerSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.appPlusButtonForeground)
                        .padding(8)
                        .background(Circle().fill(Color.appPlusButtonBackground))
                }
            }
            .padding(.horizontal, 20)
            
            if viewModel.isLoadingPlayers {
                ProgressView().frame(height: 150)
            } else if viewModel.players.isEmpty {
                PlaceholderView(
                    imageName: "person.3.fill",
                    text: "No players yet.\nTap '+' to add your first player."
                )
                .padding(.horizontal, 20)
                .frame(height: 150)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.players) { player in
                            PlayerCardViewNonObserved(player: player) {
                                self.playerToShowOptionsFor = player
                                self.showingPlayerOptionsDialog = true
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

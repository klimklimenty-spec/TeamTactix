//
//  TrainingScheduleSection.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI
import RealmSwift

struct TrainingScheduleSection: View {
    @ObservedObject var viewModel: TeamViewModel
    @Binding var initialDateForNewTraining: Date?
    @Binding var selectedTrainingIdForDetails: ObjectId?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Training Schedule")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appSectionHeaderColor)
                Spacer()
                Button {
                    self.initialDateForNewTraining = Date()
                    
                } label: {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.appBlueAccent)
                }
            }
            .padding(.horizontal, 20)
            
            if viewModel.isLoadingTrainings {
                ProgressView()
            } else if viewModel.groupedTrainings.isEmpty {
                PlaceholderView(
                    imageName: "figure.soccer",
                    text: "No trainings scheduled.\nTap '+' next to a date or the calendar icon above to add one."
                )
                .padding(.horizontal, 20)
            } else {
                ForEach(viewModel.groupedTrainings) { group in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(DateHelpers.formatShortDate(for: group.date))
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.appDateHeaderColor)
                                if !group.relativeDateString.isEmpty {
                                    Text(group.relativeDateString)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.appDateSubHeaderColor)
                                }
                            }
                            Spacer()
                            Button {
                                self.initialDateForNewTraining = group.date
                                
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.appPlusButtonForeground)
                                    .padding(7)
                                    .background(Circle().fill(Color.appPlusButtonBackground))
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        ForEach(group.trainings) { training in
                            TrainingCardViewNonObserved(training: training)
                                .padding(.horizontal, 20)
                                .onTapGesture {
                                    self.selectedTrainingIdForDetails = training._id
                                }
                        }
                    }
                    .padding(.bottom, 10)
                }
            }
        }
    }
}

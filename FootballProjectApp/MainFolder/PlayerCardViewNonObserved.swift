//
//  PlayerCardViewNonObserved.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

struct PlayerCardViewNonObserved: View {
    let player: PlayerObject
    var onMoreOptionsTap: () -> Void

    var body: some View {
        if #available(iOS 15.0, *) {
            VStack(alignment: .center, spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Group {
                        if let photoData = player.photoData, let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 30)
                                .foregroundColor(Color.appPlayerPlaceholderIconColor)
                                .frame(width: 60, height: 60)
                                .background(Color.appPlayerPlaceholderIconColor.opacity(0.2))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 10)
                }
                
                Text(player.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.appTextWhite)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                
                HStack(spacing: 4) {
                    if let number = player.jerseyNumber {
                        Text("#\(number)")
                    }
                    if player.jerseyNumber != nil && !player.position.rawValue.isEmpty {
                        Text("•")
                    } else if player.jerseyNumber == nil && player.position.rawValue.isEmpty {
                    } else if player.jerseyNumber != nil && player.position.rawValue.isEmpty {
                    } else {
                    }
                    
                    Text(player.position.rawValue)
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.appPlayerCardDetails)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
            }
            .padding(EdgeInsets(top: 5, leading: 12, bottom: 12, trailing: 12))
            .frame(width: 130, height: 150)
            .background(Color.appCardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.appCardBorder, lineWidth: 1)
            )
            .overlay {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: onMoreOptionsTap) {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color.appTextWhite.opacity(0.7))
                                .padding(15)
                        }
                    }
                    Spacer()
                }
            }
        } else {
            // Fallback on earlier versions
        }
    }
}

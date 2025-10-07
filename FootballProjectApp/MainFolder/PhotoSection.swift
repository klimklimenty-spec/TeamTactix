//
//  PhotoSection.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

struct PhotoSection: View {
    let selectedUIImage: UIImage?
    @Binding var showingPhotoSourceDialog: Bool

    var body: some View {
        VStack(spacing: 8) {
            Text("Player Photo")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appSectionHeaderText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                showingPhotoSourceDialog = true
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.appTextFieldBackground)
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .stroke(Color.appPhotoPlaceholderBorder, lineWidth: 2)
                        )

                    if let image = selectedUIImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 98, height: 98)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "camera.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 32, height: 32)
                            .foregroundColor(Color.appPhotoPlaceholderIcon)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

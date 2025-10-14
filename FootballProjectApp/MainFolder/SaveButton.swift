//
//  SaveButton.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

@available(iOS 15.0, *)
struct SaveButton: View {
    let playerName: String
    let playerNumber: String
    let selectedPosition: PlayerPosition
    let selectedUIImage: UIImage?
    let dismiss: DismissAction

    var body: some View {
        Button {
            print("Save Player tapped")
            print("Name: \(playerName), Number: \(playerNumber), Position: \(selectedPosition.rawValue)")
            if let image = selectedUIImage {
                print("Image selected with size: \(image.size)")
            }
            
            guard !playerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                   print("Player name cannot be empty.")
                   return
               }

               let number = Int(playerNumber)
               var imageData: Data? = nil
               if let uiImage = selectedUIImage {
                   imageData = uiImage.jpegData(compressionQuality: 0.8)
               }

               let success = RealmManager.shared.addPlayer(
                   name: playerName.trimmingCharacters(in: .whitespacesAndNewlines),
                   jerseyNumber: number,
                   position: selectedPosition,
                   photoData: imageData
               )

               if success {
                   print("Player saved successfully via RealmManager!")
                   dismiss()
               } else {
                   print("Failed to save player via RealmManager.")
               }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "tray.and.arrow.down.fill")
                Text("Save Player")
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.appButtonText)
            .frame(height: 52)
            .frame(maxWidth: .infinity)
            .background(Color.appBlueAccent)
            .cornerRadius(12)
        }
    }
}

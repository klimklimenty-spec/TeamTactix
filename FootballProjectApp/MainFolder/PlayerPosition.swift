//
//  AddPlayer.swift
//  FootballTrainer
//
//  Created by D K on 02.06.2025.
//


import SwiftUI
import PhotosUI

enum PlayerPosition: String, CaseIterable, Identifiable {
    case goalkeeper = "Goalkeeper"
    case defender = "Defender"
    case midfielder = "Midfielder"
    case forward = "Forward"

    var id: String { self.rawValue }
}

@available(iOS 16.0, *)
struct AddPlayerView: View {
    @Environment(\.dismiss) var dismiss

    @State private var playerName: String = ""
    @State private var playerNumber: String = ""
    @State private var selectedPosition: PlayerPosition = .midfielder

    @State private var showingPhotoSourceDialog = false
    @State private var showingImagePicker = false
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .camera
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedUIImage: UIImage? = nil

    private let positions = PlayerPosition.allCases
    
    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        ZStack {
            Color.appBackgroundDark.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                CustomNavigationBar(keyWindowSafeAreaInsets: keyWindowSafeAreaInsets, dismiss: dismiss)
                    .padding(.bottom, 20)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        PhotoSection(selectedUIImage: selectedUIImage, showingPhotoSourceDialog: $showingPhotoSourceDialog)

                        TextFieldSection(title: "Player Name",
                                         placeholder: "Enter player name",
                                         text: $playerName,
                                         keyboardType: .default)

                        TextFieldSection(title: "Number",
                                         placeholder: "Enter jersey number",
                                         text: $playerNumber,
                                         keyboardType: .numberPad)

                        PositionPickerSection(selectedPosition: $selectedPosition)

                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }
                .clipped()

                SaveButton(playerName: playerName,
                           playerNumber: playerNumber,
                           selectedPosition: selectedPosition,
                           selectedUIImage: selectedUIImage,
                           dismiss: dismiss)
                    .padding(.horizontal, 20)
                    .padding(.bottom, keyWindowSafeAreaInsets.bottom > 0 ? keyWindowSafeAreaInsets.bottom : 20)
                    .padding(.top, 10)
            }
            .foregroundColor(.appTextWhite)
        }
        .confirmationDialog("Choose Photo Source", isPresented: $showingPhotoSourceDialog, titleVisibility: .visible) {
            Button("Take Photo") {
                imagePickerSourceType = .camera
                showingImagePicker = true
            }
            Button("Choose from Library") {
                 DispatchQueue.main.async {
                    selectedPhotoItem = nil
                    imagePickerSourceType = .photoLibrary
                    showingImagePicker = true
                 }
            }
            Button("Cancel", role: .cancel) {}
        }
        .photosPicker(isPresented: Binding(
            get: { imagePickerSourceType == .photoLibrary && showingImagePicker },
            set: { newValue in
                if !newValue {
                    showingImagePicker = false
                }
            }
        ), selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared())
        .onChange(of: selectedPhotoItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    if let uiImage = UIImage(data: data) {
                        selectedUIImage = uiImage
                        showingImagePicker = false
                    }
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { imagePickerSourceType == .camera && showingImagePicker },
            set: { showingImagePicker = $0 }
        )) {
            ImagePicker(selectedImage: $selectedUIImage, sourceType: imagePickerSourceType)
        }
    }
}











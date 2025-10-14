//
//  CustomNavigationBar.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

@available(iOS 15.0, *)
struct CustomNavigationBar: View {
    let keyWindowSafeAreaInsets: EdgeInsets
    let dismiss: DismissAction

    var body: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
            Spacer()
            Text("Add Player")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Image(systemName: "arrow.left").opacity(0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(height: 56)
    }
}

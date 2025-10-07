//
//  IniterView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import SwiftUI

struct IniterView: View {
    
    @State private var isShown = false
    
    var body: some View {
        ZStack {
            Button {
                isShown.toggle()
            } label: {
                Text("open")
            }
        }
        .onAppear {
            RealmManager.shared.populateInitialDrillsIfNeeded()
        }
        .fullScreenCover(isPresented: $isShown) {
            DrillLibraryView()
        }
    }
}

#Preview {
    IniterView()
}

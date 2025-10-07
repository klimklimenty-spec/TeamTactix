//
//  DrillDetailsViewModel.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI
import RealmSwift // Если DrillObject используется напрямую
import Combine

class DrillDetailsViewModel: ObservableObject {
    // Используем сам DrillObject, так как он будет передан
    // Если бы мы загружали по ID, то использовали бы @Published var drill: DrillObject?
    let drill: DrillObject

    init(drill: DrillObject) {
        self.drill = drill
    }
}

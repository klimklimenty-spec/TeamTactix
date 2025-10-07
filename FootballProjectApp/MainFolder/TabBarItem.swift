//
//  TabBarItem.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

enum TabBarItem: String, CaseIterable, Identifiable {
    case team, strategy, drills, settings

    var id: String { self.rawValue }

    var title: String {
        switch self {
        case .team: return "Team"
        case .strategy: return "Strategy"
        case .drills: return "Drills"
        case .settings: return "Settings"
        }
    }

    var iconName: String { // Имена SF Symbols
        switch self {
        case .team: return "person.3.fill" // 👥
        case .strategy: return "rectangle.inset.filled.and.person.filled" // 🗺️ (или "map.fill" или "figure.soccer")
        case .drills: return "list.clipboard.fill" // 🏋️‍♂️ (или "figure.strengthtraining.traditional")
        case .settings: return "gearshape.fill" // ⚙️
        }
    }
}

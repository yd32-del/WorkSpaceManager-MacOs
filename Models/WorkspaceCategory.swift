//
//  WorkspaceCategory.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

enum WorkspaceCategory: String, CaseIterable, Identifiable {
    case productivity
    case development
    case creative
    case study

    var id: String { rawValue }

    var title: String {
        switch self {
        case .productivity: return "Productivity"
        case .development: return "Development"
        case .creative: return "Creative"
        case .study: return "Study"
        }
    }

    var icon: String {
        switch self {
        case .productivity: return "briefcase"
        case .development: return "chevron.left.forwardslash.chevron.right"
        case .creative: return "paintpalette"
        case .study: return "graduationcap"
        }
    }
}

enum SidebarDestination: Hashable {
    case allWorkspaces
    case category(WorkspaceCategory)
    case settings
}
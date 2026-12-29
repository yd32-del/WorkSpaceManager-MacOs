//
//  WorkspaceViewModel.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI
public import Combine

@MainActor
final class WorkspaceViewModel: ObservableObject {

    @Published var workspaces: [Workspace] = [

        Workspace(
            name: "Productivity",
            category: .productivity,
            applications: ["Safari", "Notion", "Calendar"]
        ),

        Workspace(
            name: "Development",
            category: .development,
            applications: ["VS Code", "Terminal", "Chrome"]
        ),

        Workspace(
            name: "Creative",
            category: .creative,
            applications: ["Figma", "Safari", "Photoshop"]
        ),

        Workspace(
            name: "Study",
            category: .study,
            applications: ["Chrome", "Notion", "PDF Reader"]
        )
    ]

    func createWorkspace() {
        print("Create workspace requested")
    }

    func restoreWorkspace(_ workspace: Workspace) {
        print("Restore workspace: \(workspace.name)")
    }

    func editWorkspace(_ workspace: Workspace) {
        print("Edit workspace: \(workspace.name)")
    }

    func deleteWorkspace(_ workspace: Workspace) {
        workspaces.removeAll { $0.id == workspace.id }
    }

    func duplicateWorkspace(_ workspace: Workspace) {
        let duplicate = Workspace(
            name: "\(workspace.name) Copy",
            category: workspace.category,
            applications: workspace.applications
        )

        workspaces.append(duplicate)
    }
}

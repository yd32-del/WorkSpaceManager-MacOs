//
//  WorkspaceViewModel.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//

import SwiftUI
import Combine

@MainActor
final class WorkspaceViewModel: ObservableObject {

    @Published var workspaces: [Workspace] = [

        Workspace(
            name: "Development",
            windows: [
                WorkspaceWindow(
                    applicationName: "VS Code",
                    bundleIdentifier: "com.microsoft.VSCode",
                    description: "Code Editor",
                    x: 0, y: 0, width: 0.7, height: 1
                ),
                WorkspaceWindow(
                    applicationName: "Terminal",
                    bundleIdentifier: "com.apple.Terminal",
                    description: "Command Line",
                    x: 0.7, y: 0, width: 0.3, height: 0.5
                ),
                WorkspaceWindow(
                    applicationName: "Chrome",
                    bundleIdentifier: "com.google.Chrome",
                    description: "Documentation",
                    x: 0.7, y: 0.5, width: 0.3, height: 0.5
                )
            ]
        ),

        Workspace(
            name: "Productivity",
            windows: [
                WorkspaceWindow(
                    applicationName: "Safari",
                    bundleIdentifier: "com.apple.Safari",
                    description: "Web browsing",
                    x: 0, y: 0, width: 0.65, height: 1
                ),
                WorkspaceWindow(
                    applicationName: "Calendar",
                    bundleIdentifier: "com.apple.iCal",
                    description: "Schedule",
                    x: 0.65, y: 0, width: 0.35, height: 0.5
                ),
                WorkspaceWindow(
                    applicationName: "Notes",
                    bundleIdentifier: "com.apple.Notes",
                    description: "Notes",
                    x: 0.65, y: 0.5, width: 0.35, height: 0.5
                )
            ]
        )
    ]

    func createWorkspace(name: String = "New Workspace") -> Workspace {
        let newWorkspace = Workspace(
            name: name,
            windows: []
        )

        workspaces.append(newWorkspace)

        return newWorkspace
    }

    func restoreWorkspace(_ workspace: Workspace) {
        print("Restore: \(workspace.name)")
    }

    func editWorkspace(_ workspace: Workspace) {
        print("Edit: \(workspace.name)")
    }

    func deleteWorkspace(_ workspace: Workspace) {
        workspaces.removeAll { $0.id == workspace.id }
    }
    
    func saveWorkspace(_ workspace: Workspace) {
        print("Save: \(workspace.name)")
    }

    func duplicateWorkspace(_ workspace: Workspace) {
        let copy = Workspace(
            name: "\(workspace.name) Copy",
            windows: workspace.windows
        )

        workspaces.append(copy)
    }
}

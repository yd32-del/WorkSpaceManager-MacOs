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
    
    private let persistence = WorkspacePersistenceService()
    private let restoration = WindowRestorationService()

    @Published var workspaces: [Workspace] = []

    init() {
        do {
            workspaces = try persistence.load() ?? []
        } catch {
            print("Failed to load workspaces: \(error)")
            workspaces = []
        }
    }
    
    private func persistWorkspaces() {

        do {
            try persistence.save(workspaces)
            print("Workspaces persisted successfully.")

        } catch {
            print("Failed to persist workspaces: \(error)")
        }
    }
    
    
    func renameWorkspace(
        _ workspace: Workspace,
        to newName: String
    ) {

        let trimmedName = newName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // Prevent empty workspace names.
        guard !trimmedName.isEmpty else {
            return
        }

        // Find the workspace using its UUID.
        guard let index = workspaces.firstIndex(
            where: { $0.id == workspace.id }
        ) else {
            return
        }

        // Avoid unnecessary writes.
        guard workspaces[index].name != trimmedName else {
            return
        }

        // Update workspace name.
        workspaces[index].name = trimmedName

        // Save changes to JSON.
        persistWorkspaces()

        print("Workspace renamed to: \(trimmedName)")
    }

    func createWorkspace(name: String? = nil) -> Workspace {

        let newWorkspace = Workspace(
            name: name ?? generateWorkspaceName(),
            windows: []
        )

        workspaces.append(newWorkspace)

        persistWorkspaces()

        return newWorkspace
    }

   
    func restoreWorkspace(_ workspace: Workspace) {
        restoration.restore(workspace: workspace)
    }
    func editWorkspace(_ workspace: Workspace) {
        print("Edit: \(workspace.name)")
    }

    func deleteWorkspace(_ workspace: Workspace) {
        workspaces.removeAll { $0.id == workspace.id }
        persistWorkspaces()
    }

    func saveWorkspace(_ workspace: Workspace) {

        // Find the workspace we want to update
        guard let index = workspaces.firstIndex(
            where: { $0.id == workspace.id }
        ) else {
            print("Workspace not found.")
            return
        }

        // Capture all currently visible windows
        let capturedWindows = WindowCaptureService.captureWindows()
        
        guard !capturedWindows.isEmpty else {

            print("""
            Workspace save cancelled.
            No accessible windows were captured.
            Previous configuration preserved.
            """)

            return
        }
        
        // Replace the existing window configuration
        workspaces[index].windows = capturedWindows
        persistWorkspaces()

        print("""
        Workspace saved successfully!
        Name: \(workspaces[index].name)
        Windows captured: \(capturedWindows.count)
        """)
    }
    
    // MARK: - Save As New Workspace

    @discardableResult
    func saveAsNewWorkspace() -> Workspace? {

        // Capture the current desktop configuration.
        let capturedWindows = WindowCaptureService.captureWindows()

        // Prevent creating an empty workspace if capture fails.
        guard !capturedWindows.isEmpty else {

            print("No windows captured. Workspace creation cancelled.")

            return nil
        }

        // Generate a unique default workspace name.
        let name = generateWorkspaceName()

        // Create workspace with captured windows.
        let newWorkspace = Workspace(
            name: name,
            windows: capturedWindows
        )

        // Add to published workspace collection.
        workspaces.append(newWorkspace)

        // Save to JSON.
        persistWorkspaces()

        print("""
        New workspace created!
        Name: \(newWorkspace.name)
        Windows captured: \(capturedWindows.count)
        """)

        return newWorkspace
    }

    func duplicateWorkspace(_ workspace: Workspace) {
        let copy = Workspace(
            name: "\(workspace.name) Copy",
            windows: workspace.windows
        )

        workspaces.append(copy)
        persistWorkspaces()
    }
    

    //Creates a New workspace name
    private func generateWorkspaceName() -> String {

        let baseName = "New Workspace"

        let existingNames = Set(
            workspaces.map { $0.name.lowercased() }
        )

        // Use the default name if available.
        if !existingNames.contains(baseName.lowercased()) {

            return baseName
        }

        // Find the next available number.
        var number = 2

        while existingNames.contains(
            "\(baseName) \(number)".lowercased()
        ) {

            number += 1
        }

        return "\(baseName) \(number)"
    }
    
}

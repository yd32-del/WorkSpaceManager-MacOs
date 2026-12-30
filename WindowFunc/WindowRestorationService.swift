//
//  WindowRestorationService.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 30/12/2026.
//


import AppKit

final class WindowRestorationService {

    func restore(workspace: Workspace) {
        // Sort windows by stacking order
        let orderedWindows = workspace.windows.sorted {
            $0.zIndex > $1.zIndex
        }

        var launchedApplications = Set<String>()

        for window in orderedWindows {
            let bundleID = window.bundleIdentifier

            // Avoid launching duplicate applications
            guard !launchedApplications.contains(bundleID) else {
                continue
            }

            launchedApplications.insert(bundleID)

            // Find application
            guard let appURL = NSWorkspace.shared.urlForApplication(
                withBundleIdentifier: bundleID
            ) else {
                print("Application not found: \(window.applicationName)")
                continue
            }

            // Launch application
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true

            NSWorkspace.shared.openApplication(
                at: appURL,
                configuration: configuration
            ) { application, error in

                if let error = error {
                    print("Failed to launch \(window.applicationName): \(error)")
                } else {
                    print("Launched \(window.applicationName)")
                }
            }
        }
    }
}
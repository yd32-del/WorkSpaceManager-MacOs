//
//  MenuBarView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//

import SwiftUI

struct MenuBarView: Scene {

    @ObservedObject var viewModel: WorkspaceViewModel

    var body: some Scene {

        MenuBarExtra(
            "WorkspaceManager",
            systemImage: "square.stack.3d.up"
        ) {

            // MARK: - Save Workspace

            Menu("Save Workspace") {

                // Save to a new workspace.
                Button {

                    viewModel.saveAsNewWorkspace()

                } label: {

                    Label(
                        "New Workspace",
                        systemImage: "plus"
                    )
                }

                // Only show divider if existing workspaces exist.
                if !viewModel.workspaces.isEmpty {

                    Divider()
                }

                // Save to an existing workspace.
                ForEach(viewModel.workspaces) { workspace in

                    Button(workspace.name) {

                        viewModel.saveWorkspace(workspace)
                    }
                }
            }

            // MARK: - Load Workspace

            Menu("Load Workspace") {

                ForEach(viewModel.workspaces) { workspace in

                    Button(workspace.name) {

                        viewModel.restoreWorkspace(workspace)
                    }
                }
            }
            .disabled(viewModel.workspaces.isEmpty)

            Divider()

            // MARK: - Open Application

            Button("Open WorkspaceManager") {

                NSApp.activate(ignoringOtherApps: true)
            }
        }
        .menuBarExtraStyle(.menu)
    }
}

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

        MenuBarExtra("WorkspaceManager",
                     systemImage: "square.stack.3d.up") {

            // Save Workspace submenu
            Menu("Save Workspace") {

                ForEach(viewModel.workspaces) { workspace in

                    Button(workspace.name) {
                        viewModel.saveWorkspace(workspace)
                    }
                }
            }
            .disabled(viewModel.workspaces.isEmpty)

            // Load Workspace submenu
            Menu("Load Workspace") {

                ForEach(viewModel.workspaces) { workspace in

                    Button(workspace.name) {
                        viewModel.restoreWorkspace(workspace)
                    }
                }
            }
            .disabled(viewModel.workspaces.isEmpty)

            Divider()

            Button("Open WorkspaceManager") {
                NSApp.activate(ignoringOtherApps: true)
            }
        }
        .menuBarExtraStyle(.menu)
    }
}

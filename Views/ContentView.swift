//
//  ContentView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//

import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = WorkspaceViewModel()

    @State private var selection: SidebarDestination? = .allWorkspaces

    private var currentDestination: SidebarDestination {
        selection ?? .allWorkspaces
    }

    private var displayedWorkspaces: [Workspace] {

        switch currentDestination {

        case .allWorkspaces:
            return viewModel.workspaces

        case .category(let category):
            return viewModel.workspaces.filter {
                $0.category == category
            }

        case .settings:
            return []
        }
    }

    private var pageTitle: String {

        switch currentDestination {

        case .allWorkspaces:
            return "All Workspaces"

        case .category(let category):
            return category.title

        case .settings:
            return "Settings"
        }
    }

    var body: some View {

        NavigationSplitView {

            SidebarView(
                selection: $selection,
                onCreateWorkspace: {
                    viewModel.createWorkspace()
                }
            )
            .navigationSplitViewColumnWidth(
                min: 180,
                ideal: 210,
                max: 260
            )

        } detail: {

            if currentDestination == .settings {

                Text("Settings")
                    .font(.largeTitle)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            } else {

                WorkspaceListView(
                    title: pageTitle,
                    workspaces: displayedWorkspaces,

                    onRestore: {
                        viewModel.restoreWorkspace($0)
                    },

                    onEdit: {
                        viewModel.editWorkspace($0)
                    },

                    onDuplicate: {
                        viewModel.duplicateWorkspace($0)
                    },

                    onDelete: {
                        viewModel.deleteWorkspace($0)
                    }
                )
            }
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 850, minHeight: 550)
    }
}

#Preview {
    ContentView()
}

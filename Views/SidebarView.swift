//
//  SideBar.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//

import SwiftUI

struct SidebarView: View {

    @Binding var selection: SidebarDestination?

    let onCreateWorkspace: () -> Void

    var body: some View {

        List(selection: $selection) {

            Section {

                Label("All Workspaces", systemImage: "square.grid.2x2")
                    .tag(SidebarDestination.allWorkspaces)

            }

            Section("Categories") {

                ForEach(WorkspaceCategory.allCases) { category in

                    Label(category.title, systemImage: category.icon)
                        .tag(SidebarDestination.category(category))
                }
            }

            Section {

                Button(action: onCreateWorkspace) {
                    Label("New Workspace", systemImage: "plus")
                }
                .buttonStyle(.plain)

                Label("Settings", systemImage: "gearshape")
                    .tag(SidebarDestination.settings)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Workspaces")
    }
}

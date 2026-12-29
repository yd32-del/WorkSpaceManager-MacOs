//
//  SideBar.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//

import SwiftUI

struct SidebarView: View {

    let workspaces: [Workspace]

    @Binding var selection: UUID?

    let onCreateWorkspace: () -> Void
    let onOpenSettings: () -> Void
    let onDeleteWorkspace: (Workspace) -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Image(systemName: "square.grid.2x2.fill")
                    .foregroundStyle(.blue)

                Text("Workspaces")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)

            List(selection: $selection) {

                ForEach(workspaces) { workspace in
                    HStack(spacing: 10) {
                        // Workspace information
                        VStack(alignment: .leading, spacing: 4) {
                            Text(workspace.name)
                                .font(.headline)

                            Text("\(workspace.windows.count) applications")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        // Delete button
                        Button(role: .destructive) {
                            onDeleteWorkspace(workspace)
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.borderless)
                        .help("Delete workspace")
                    }
                    .padding(.vertical, 6)
                    .tag(workspace.id)
                }
            }
            .listStyle(.sidebar)

            Button(action: onCreateWorkspace) {

                Label("New Workspace", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal, 16)

            Divider()

            Button(action: onOpenSettings) {

                Label("Settings", systemImage: "gearshape")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial)
    }
}

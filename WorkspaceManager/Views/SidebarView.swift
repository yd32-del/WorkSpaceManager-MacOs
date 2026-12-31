//
//  SideBar.swift
//  WorkspaceManager
//
//
//  SideBar.swift
//  WorkspaceManager
//

import SwiftUI

struct SidebarView: View {

    let workspaces: [Workspace]

    @Binding var selection: UUID?

    @Binding var editingWorkspaceID: UUID?

    let onCreateWorkspace: () -> Void

    let onOpenSettings: () -> Void

    let onDeleteWorkspace: (Workspace) -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            // MARK: - Header

            HStack {

                Image(systemName: "square.grid.2x2.fill")
                    .foregroundStyle(.blue)

                Text("Workspaces")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)

            // MARK: - Workspace List

            ScrollViewReader { proxy in

                List(selection: $selection) {

                    ForEach(workspaces) { workspace in

                        HStack(spacing: 10) {

                            // Workspace information
                            VStack(alignment: .leading, spacing: 4) {

                                EditableWorkspaceTitle(
                                    workspace: workspace,
                                    editingWorkspaceID: $editingWorkspaceID
                                )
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
                        .id(workspace.id)
                    }
                }
                .listStyle(.sidebar)

                // Scroll to newly created workspace.
                .onChange(of: editingWorkspaceID) { _, newID in

                    guard let newID else {
                        return
                    }

                    proxy.scrollTo(
                        newID,
                        anchor: .center
                    )
                }
            }

            // MARK: - Create Workspace

            Button(action: onCreateWorkspace) {

                Label(
                    "New Workspace",
                    systemImage: "plus"
                )
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }
            .buttonStyle(.bordered)
            .padding(.horizontal, 16)

            Divider()

            // MARK: - Settings

            Button(action: onOpenSettings) {

                Label(
                    "Settings",
                    systemImage: "gearshape"
                )
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(.regularMaterial)
    }
}

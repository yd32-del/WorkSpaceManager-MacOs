//
//  ContentView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

struct ContentView: View {

    @EnvironmentObject var viewModel: WorkspaceViewModel

    @State private var selectedWorkspaceID: UUID? = nil

    private var selectedWorkspace: Workspace? {
        viewModel.workspaces.first {
            $0.id == selectedWorkspaceID
        }
    }

    var body: some View {

        HSplitView {

            // MARK: Sidebar

            SidebarView(
                workspaces: viewModel.workspaces,
                selection: $selectedWorkspaceID,
                onCreateWorkspace: {
                    let newWorkspace = viewModel.createWorkspace()
                    selectedWorkspaceID = newWorkspace.id
                },
                onOpenSettings: {
                    print("Open settings")
                },
                onDeleteWorkspace: { workspace in
                    viewModel.deleteWorkspace(workspace)

                    // If the deleted workspace was selected,
                    // select another workspace.
                    if selectedWorkspaceID == workspace.id {
                        selectedWorkspaceID = viewModel.workspaces.first?.id
                    }
                }
            )
            .frame(minWidth: 220, idealWidth: 300)

            // MARK: Main Content

            Group {

                if let workspace = selectedWorkspace {

                    ScrollView {

                        VStack(alignment: .leading, spacing: 28) {

                            // Header

                            HStack {

                                VStack(alignment: .leading, spacing: 5) {

                                    Text(workspace.name)
                                        .font(.largeTitle)
                                        .fontWeight(.bold)

                                    Text("Workspace configuration")
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Button {
                                    viewModel.editWorkspace(workspace)
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .buttonStyle(.bordered)

                                Button {
                                    viewModel.restoreWorkspace(workspace)
                                } label: {
                                    Label("Restore", systemImage: "play.fill")
                                }
                                .buttonStyle(.borderedProminent)
                            }

                            // Desktop Preview

                            WorkspacePreviewView(
                                workspace: workspace
                            )

                            // Application List

                            WorkspaceApplicationsView(
                                workspace: workspace
                            )
                        }
                        .padding(28)
                    }

                } else {

                    ContentUnavailableView(
                        "No Workspace Selected",
                        systemImage: "rectangle.3.group",
                        description: Text(
                            "Select a workspace or create a new one."
                        )
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(minWidth: 500, maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 1000, minHeight: 650)
        .onAppear {
            if selectedWorkspaceID == nil {
                selectedWorkspaceID = viewModel.workspaces.first?.id
            }
        }
    }
}

#Preview {
    ContentView()
            .environmentObject(WorkspaceViewModel())
}

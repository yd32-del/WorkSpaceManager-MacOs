//
//  WorkspaceListView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

struct WorkspaceListView: View {

    let title: String
    let workspaces: [Workspace]

    let onRestore: (Workspace) -> Void
    let onEdit: (Workspace) -> Void
    let onDuplicate: (Workspace) -> Void
    let onDelete: (Workspace) -> Void

    @State private var searchText = ""

    private var filteredWorkspaces: [Workspace] {
        guard !searchText.isEmpty else {
            return workspaces
        }

        return workspaces.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 20) {

            HStack {

                Text(title)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Spacer()

                TextField("Search workspaces", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 220)
            }

            Text("Your saved configurations")
                .foregroundStyle(.secondary)

            if filteredWorkspaces.isEmpty {

                ContentUnavailableView.search(
                    text: searchText
                )

            } else {

                ScrollView {

                    LazyVStack(spacing: 12) {

                        ForEach(filteredWorkspaces) { workspace in

                            WorkspaceRowView(
                                workspace: workspace,
                                onRestore: onRestore,
                                onEdit: onEdit,
                                onDuplicate: onDuplicate,
                                onDelete: onDelete
                            )
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
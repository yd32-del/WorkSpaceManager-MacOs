//
//  WorkspaceRowView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

struct WorkspaceRowView: View {

    let workspace: Workspace

    let onRestore: (Workspace) -> Void
    let onEdit: (Workspace) -> Void
    let onDuplicate: (Workspace) -> Void
    let onDelete: (Workspace) -> Void

    var body: some View {

        HStack(spacing: 16) {

            Image(systemName: workspace.category.icon)
                .font(.title2)
                .frame(width: 45, height: 45)
                .background(.quaternary)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 5) {

                Text(workspace.name)
                    .font(.headline)

                Text(workspace.applications.joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                onRestore(workspace)
            } label: {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)
            .help("Restore workspace")

            Menu {

                Button("Edit") {
                    onEdit(workspace)
                }

                Button("Duplicate") {
                    onDuplicate(workspace)
                }

                Divider()

                Button("Delete", role: .destructive) {
                    onDelete(workspace)
                }

            } label: {
                Image(systemName: "ellipsis")
                    .font(.title3)
                    .frame(width: 30, height: 30)
            }
            .menuStyle(.borderlessButton)
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(.quaternary, lineWidth: 1)
        }
    }
}
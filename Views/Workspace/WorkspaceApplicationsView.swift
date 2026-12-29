//
//  WorkspaceApplicationsView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

// Application that are in the preview listed below
struct WorkspaceApplicationsView: View {

    let workspace: Workspace

    var body: some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack {

                Text("Applications")
                    .font(.title3)
                    .fontWeight(.semibold)

                Spacer()

                Text("\(workspace.windows.count) applications")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(workspace.windows) { window in

                HStack(spacing: 12) {

                    Image(systemName: "app")
                        .font(.title2)
                        .frame(width: 36, height: 36)
                        .background(.quaternary)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    VStack(alignment: .leading, spacing: 3) {

                        Text(window.applicationName)
                            .fontWeight(.medium)

                        Text(window.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
                .padding(8)
            }
        }
    }
}

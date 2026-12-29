//
//  WorkspacePreviewView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

//Preview of layout
struct WorkspacePreviewView: View {

    let workspace: Workspace

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {

                VStack(alignment: .leading, spacing: 4) {

                    Text("Desktop Preview")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Visual representation of your workspace")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }

                Spacer()

                Label("MacBook Display", systemImage: "display")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geometry in

                ZStack {

                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(nsColor: .windowBackgroundColor))

                    ForEach(workspace.windows) { window in

                        WorkspaceWindowCard(window: window)
                            .frame(
                                width: geometry.size.width * window.width,
                                height: geometry.size.height * window.height
                            )
                            .position(
                                x: geometry.size.width *
                                    (window.x + window.width / 2),

                                y: geometry.size.height *
                                    (window.y + window.height / 2)
                            )
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.quaternary, lineWidth: 1)
                }
            }
            .aspectRatio(16 / 10, contentMode: .fit)
        }
    }
}

//
//  WorkspaceWindowCard.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import SwiftUI

// Each individual applucation in the preview screen. 
struct WorkspaceWindowCard: View {

    let window: WorkspaceWindow

    private var applicationIcon: String {

        switch window.applicationName {

        case "VS Code":
            return "chevron.left.forwardslash.chevron.right"

        case "Terminal":
            return "terminal"

        case "Chrome":
            return "globe"

        case "Safari":
            return "safari"

        case "Calendar":
            return "calendar"

        case "Notes":
            return "note.text"

        default:
            return "app"
        }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 5) {

                Circle()
                    .fill(.red.opacity(0.8))

                Circle()
                    .fill(.yellow.opacity(0.8))

                Circle()
                    .fill(.green.opacity(0.8))

                Spacer()

                Image(systemName: applicationIcon)
                    .foregroundStyle(.secondary)
            }
            .frame(height: 8)

            Divider()

            Label(
                window.applicationName,
                systemImage: applicationIcon
            )
            .font(.caption)
            .fontWeight(.semibold)
            .lineLimit(1)
            .minimumScaleFactor(0.7)

            Text(window.description)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 7))
        .overlay {
            RoundedRectangle(cornerRadius: 7)
                .stroke(.quaternary, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.08), radius: 3)
    }
}

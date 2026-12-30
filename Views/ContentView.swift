//
//  ContentView.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//

import SwiftUI

struct ContentView: View {

    @EnvironmentObject var viewModel: WorkspaceViewModel

    // MARK: - State

    @State private var selectedWorkspaceID: UUID?

    @State private var editingWorkspaceID: UUID?

    // MARK: - Selected Workspace

    private var selectedWorkspace: Workspace? {

        viewModel.workspaces.first {
            $0.id == selectedWorkspaceID
        }
    }

    // MARK: - Body

    var body: some View {

        HSplitView {

            // MARK: - Sidebar

            SidebarView(

                workspaces: viewModel.workspaces,

                selection: $selectedWorkspaceID,

                editingWorkspaceID: $editingWorkspaceID,

                onCreateWorkspace: {

                    let newWorkspace = viewModel.createWorkspace()

                    // Select the newly created workspace.
                    selectedWorkspaceID = newWorkspace.id

                    // Automatically begin editing its sidebar title.
                    editingWorkspaceID = newWorkspace.id
                },

                onOpenSettings: {

                    print("Open settings")
                },

                onDeleteWorkspace: { workspace in

                    viewModel.deleteWorkspace(workspace)

                    // Clear editing state if necessary.
                    if editingWorkspaceID == workspace.id {

                        editingWorkspaceID = nil
                    }

                    // Select another workspace if necessary.
                    if selectedWorkspaceID == workspace.id {

                        selectedWorkspaceID =
                            viewModel.workspaces.first?.id
                    }
                }
            )
            .frame(minWidth: 220, idealWidth: 300)

            // MARK: - Main Content

            Group {

                if let workspace = selectedWorkspace {

                    ScrollView {

                        VStack(alignment: .leading, spacing: 28) {

                            // MARK: Header

                            HStack {

                                VStack(
                                    alignment: .leading,
                                    spacing: 5
                                ) {

                                    // Editable workspace title.
                                    EditableWorkspaceTitle(
                                        workspace: workspace
                                    )
                                    .font(.largeTitle)
                                    .fontWeight(.bold)

                                    Text("Workspace configuration")
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                // Restore workspace.
                                Button {

                                    viewModel.restoreWorkspace(workspace)

                                } label: {

                                    Label(
                                        "Restore",
                                        systemImage: "play.fill"
                                    )
                                }
                                .buttonStyle(.borderedProminent)
                            }

                            // MARK: Desktop Preview

                            WorkspacePreviewView(
                                workspace: workspace
                            )

                            // MARK: Application List

                            WorkspaceApplicationsView(
                                workspace: workspace
                            )
                        }
                        .padding(28)
                    }
                    .id(workspace.id)

                } else {

                    // MARK: Empty State

                    ContentUnavailableView(

                        "No Workspace Selected",

                        systemImage: "rectangle.3.group",

                        description: Text(
                            "Select a workspace or create a new one."
                        )
                    )
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                }
            }
            .frame(
                minWidth: 500,
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
        .frame(minWidth: 1000, minHeight: 650)

        // MARK: - Initial Selection

        .onAppear {

            if selectedWorkspaceID == nil {

                selectedWorkspaceID =
                    viewModel.workspaces.first?.id
            }
        }
    }
}

// MARK: - Editable Workspace Title

struct EditableWorkspaceTitle: View {

    @EnvironmentObject var viewModel: WorkspaceViewModel

    let workspace: Workspace

    // Used to automatically edit newly created workspaces.
    @Binding var editingWorkspaceID: UUID?

    // MARK: - Editing State

    @State private var isEditing = false

    @State private var editedName = ""

    @State private var textSelection: TextSelection?

    @FocusState private var isFocused: Bool

    // MARK: - Initialisation

    init(
        workspace: Workspace,
        editingWorkspaceID: Binding<UUID?> = .constant(nil)
    ) {

        self.workspace = workspace

        self._editingWorkspaceID = editingWorkspaceID
    }

    // MARK: - Body

    var body: some View {

        HStack(spacing: 8) {

            if isEditing {

                // MARK: Editing Mode

                TextField(
                    "Workspace name",
                    text: $editedName,
                    selection: $textSelection
                )
                .textFieldStyle(.plain)
                .focused($isFocused)

                // Automatically focus and select the entire name.
                .task {

                    isFocused = true

                    // Allow SwiftUI to establish keyboard focus.
                    await Task.yield()

                    guard !Task.isCancelled,
                          isEditing else {
                        return
                    }

                    // Highlight the entire workspace name.
                    textSelection = TextSelection(
                        range: editedName.startIndex..<editedName.endIndex
                    )
                }

                // Press Enter to save.
                .onSubmit {

                    saveName()
                }

                // Press Escape to cancel.
                .onExitCommand {

                    cancelEditing()
                }

                // Cancel editing when keyboard focus is lost.
                .onChange(of: isFocused) { _, focused in

                    if !focused && isEditing {

                        cancelEditing()
                    }
                }

            } else {

                // MARK: Display Mode

                Text(workspace.name)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .onTapGesture(count: 2) {

                        beginEditing()
                    }
                    .help("Double-click to rename")

                // Rename button.
                Button {

                    beginEditing()

                } label: {

                    Image(systemName: "pencil")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.borderless)
                .help("Rename workspace")
                .accessibilityLabel("Rename workspace")
            }
        }

        // MARK: - Automatic Editing

        // Automatically enter editing mode when this
        // workspace has just been created in the sidebar.
        .onChange(
            of: editingWorkspaceID,
            initial: true
        ) { _, newID in

            if newID == workspace.id && !isEditing {

                beginEditing()
            }
        }
    }

    // MARK: - Begin Editing

    private func beginEditing() {

        // Prepopulate the field with the existing name.
        editedName = workspace.name

        // Clear any previous text selection.
        textSelection = nil

        // Replace the title with a text field.
        isEditing = true
    }

    // MARK: - Save Name

    private func saveName() {

        let trimmedName = editedName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // Prevent empty workspace names.
        guard !trimmedName.isEmpty else {

            cancelEditing()
            return
        }

        // Only persist if the name has changed.
        if trimmedName != workspace.name {

            viewModel.renameWorkspace(
                workspace,
                to: trimmedName
            )
        }

        finishEditing()
    }

    // MARK: - Cancel Editing

    private func cancelEditing() {

        // Restore the original workspace name.
        editedName = workspace.name

        finishEditing()
    }

    // MARK: - Finish Editing

    private func finishEditing() {

        isEditing = false

        isFocused = false

        textSelection = nil

        // Clear automatic editing state.
        if editingWorkspaceID == workspace.id {

            editingWorkspaceID = nil
        }
    }
}

// MARK: - Preview

#Preview {

    ContentView()
        .environmentObject(WorkspaceViewModel())
}

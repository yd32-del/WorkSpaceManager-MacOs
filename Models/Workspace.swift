import Foundation

struct Workspace: Identifiable, Codable {

    let id: UUID
    var name: String
    var windows: [WorkspaceWindow]

    init(
        id: UUID = UUID(),
        name: String,
        windows: [WorkspaceWindow]
    ) {
        self.id = id
        self.name = name
        self.windows = windows
    }
}

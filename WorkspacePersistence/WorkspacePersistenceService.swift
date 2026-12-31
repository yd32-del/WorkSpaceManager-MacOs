//
//  WorkspacePersistenceService.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 30/12/2026.
//


import Foundation

struct WorkspacePersistenceService {

    private let fileURL: URL

    init() {

        // Get the Application Support directory
        let applicationSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]

        // Create a dedicated WorkspaceManager directory
        let directory = applicationSupport.appendingPathComponent(
            "WorkspaceManager",
            isDirectory: true
        )

        // Create directory if it doesn't exist
        try? FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        // JSON file location
        fileURL = directory.appendingPathComponent("workspaces.json")
    }

    // MARK: - Save

    func save(_ workspaces: [Workspace]) throws {

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(workspaces)

        try data.write(to: fileURL, options: .atomic)
    }

    // MARK: - Load

    func load() throws -> [Workspace]? {
        // Check whether a saved workspace file exists
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        print("JSON location: \(fileURL.path)")
        let data = try Data(contentsOf: fileURL)

        let decoder = JSONDecoder()
        return try decoder.decode([Workspace].self, from: data)
    }
}

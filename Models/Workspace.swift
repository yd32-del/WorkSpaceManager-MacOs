//
//  Workspace.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import Foundation

struct Workspace: Identifiable {
    let id: UUID
    var name: String
    var category: WorkspaceCategory
    var applications: [String]

    init(
        id: UUID = UUID(),
        name: String,
        category: WorkspaceCategory,
        applications: [String]
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.applications = applications
    }
}
//
//  WorkspaceWindow.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import Foundation

struct WorkspaceWindow: Identifiable, Codable {

    var id: UUID

    var applicationName: String
    var bundleIdentifier: String
    var description: String

    // Normalised coordinates (0.0 - 1.0)
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat

    // Window stacking order
    var zIndex: Int

    init(
        id: UUID = UUID(),
        applicationName: String,
        bundleIdentifier: String,
        description: String,
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        height: CGFloat,
        zIndex: Int
    ) {
        self.id = id
        self.applicationName = applicationName
        self.bundleIdentifier = bundleIdentifier
        self.description = description
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.zIndex = zIndex
    }
}

//
//  WorkspaceWindow.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//


import Foundation

struct WorkspaceWindow: Identifiable {
    let id = UUID()

    var applicationName: String
    var bundleIdentifier: String
    var description: String

    // Normalised coordinates (0.0 - 1.0)
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat
    var zIndex: Int
}

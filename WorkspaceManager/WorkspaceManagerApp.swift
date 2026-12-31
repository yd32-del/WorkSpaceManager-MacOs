//
//  WorkspaceManagerApp.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 29/12/2026.
//
import SwiftUI

@main
struct WorkspaceManagerApp: App {

    @StateObject private var viewModel = WorkspaceViewModel()

    var body: some Scene {

        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }

        MenuBarView(viewModel: viewModel)
    }
}

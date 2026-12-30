//
//  WindowCaptureService.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 30/12/2026.
//


import AppKit
import CoreGraphics

struct WindowCaptureService {

    static func captureWindows() -> [WorkspaceWindow] {

        // Get the primary display dimensions
        let screenBounds = CGDisplayBounds(CGMainDisplayID())

        // Retrieve currently visible windows.
        // macOS returns these in front-to-back order.
        guard let windowList = CGWindowListCopyWindowInfo(
            .optionOnScreenOnly,
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return []
        }

        var capturedWindows: [WorkspaceWindow] = []

        for window in windowList {

            // Only capture normal application windows
            guard
                let layer = window[kCGWindowLayer as String] as? Int,
                layer == 0,
                let ownerPID = window[kCGWindowOwnerPID as String] as? pid_t,
                let boundsValue = window[kCGWindowBounds as String],
                let bounds = CGRect(
                    dictionaryRepresentation: boundsValue as! CFDictionary
                )
            else {
                continue
            }
            // Retrieve application information
            guard let application = NSRunningApplication(
                processIdentifier: ownerPID
            ) else {
                continue
            }

            let applicationName = application.localizedName ?? "Unknown"

            let bundleIdentifier = application.bundleIdentifier ?? ""

            let windowDescription =
                window[kCGWindowName as String] as? String ?? ""

            // Normalise coordinates
            let normalisedX =
                (bounds.minX - screenBounds.minX) / screenBounds.width

            let normalisedY =
                (bounds.minY - screenBounds.minY) / screenBounds.height

            let normalisedWidth =
                bounds.width / screenBounds.width

            let normalisedHeight =
                bounds.height / screenBounds.height

            // Create the captured window
            let capturedWindow = WorkspaceWindow(
                applicationName: applicationName,
                bundleIdentifier: bundleIdentifier,
                description: windowDescription,
                x: normalisedX,
                y: normalisedY,
                width: normalisedWidth,
                height: normalisedHeight,
                zIndex: capturedWindows.count
            )

            capturedWindows.append(capturedWindow)
        }

        return capturedWindows
    }
}

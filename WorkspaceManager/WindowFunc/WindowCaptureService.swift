//
//  WindowCaptureService.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 30/12/2026.
//

import AppKit
import ApplicationServices
import CoreGraphics

struct WindowCaptureService {

    // MARK: - Accessibility Window Representation

    private struct AccessibleWindow {

        let title: String
        let frame: CGRect
    }

    // MARK: - Capture Workspace Windows

    static func captureWindows() -> [WorkspaceWindow] {

        print("\n========================================")
        print("CAPTURING WORKSPACE")
        print("========================================")

        // Check Accessibility permissions.
        guard AXIsProcessTrusted() else {

            print("ERROR: Accessibility permission required.")

            return []
        }

        // Get primary display dimensions.
        let screenBounds = CGDisplayBounds(
            CGMainDisplayID()
        )

        print("""
        Primary display width: \(screenBounds.width)
        Primary display height: \(screenBounds.height)
        """)

        // Retrieve visible windows in front-to-back order.
        guard let windowList = CGWindowListCopyWindowInfo(
            .optionOnScreenOnly,
            kCGNullWindowID
        ) as? [[String: Any]] else {

            print("ERROR: Could not retrieve window list.")

            return []
        }

        var capturedWindows: [WorkspaceWindow] = []

        // Cache Accessibility windows by application PID.
        // Avoid retrieving the same application's windows repeatedly.
        var windowCache: [pid_t: [AccessibleWindow]] = [:]

        // Track which Accessibility windows have already been matched.
        var usedWindows: [pid_t: Set<Int>] = [:]

        for windowInfo in windowList {

            // MARK: Filter Core Graphics Windows

            guard
                let layer = windowInfo[
                    kCGWindowLayer as String
                ] as? Int,

                layer == 0,

                let ownerPID = windowInfo[
                    kCGWindowOwnerPID as String
                ] as? pid_t,

                let boundsDictionary = windowInfo[
                    kCGWindowBounds as String
                ] as? [String: Any],

                let bounds = CGRect(
                    dictionaryRepresentation:
                        boundsDictionary as CFDictionary
                )

            else {
                continue
            }

            // Ignore invalid window dimensions.
            guard bounds.width > 0,
                  bounds.height > 0 else {
                continue
            }

            // Retrieve application information.
            guard let application = NSRunningApplication(
                processIdentifier: ownerPID
            ) else {
                continue
            }

            guard let bundleIdentifier =
                    application.bundleIdentifier,
                  !bundleIdentifier.isEmpty else {

                continue
            }

            // Exclude WorkspaceManager itself.
            guard bundleIdentifier !=
                    Bundle.main.bundleIdentifier else {

                continue
            }

            // Ignore background-only applications.
            guard application.activationPolicy == .regular
            else {
                continue
            }

            let applicationName =
                application.localizedName ?? "Unknown"

            // MARK: Retrieve Accessibility Windows

            if windowCache[ownerPID] == nil {

                windowCache[ownerPID] =
                    getAccessibilityWindows(
                        pid: ownerPID,
                        applicationName: applicationName
                    )
            }

            let accessibleWindows =
                windowCache[ownerPID] ?? []

            let alreadyUsed =
                usedWindows[ownerPID] ?? []

            // Match the Core Graphics window to its
            // corresponding Accessibility window.
            guard let matchedIndex = findMatchingWindow(
                bounds: bounds,
                windows: accessibleWindows,
                usedIndices: alreadyUsed
            ) else {

                print("""
                Skipping unmatched window:
                Application: \(applicationName)
                Bounds: \(bounds)
                """)

                continue
            }

            // Prevent matching the same window twice.
            usedWindows[ownerPID, default: []]
                .insert(matchedIndex)

            let matchedWindow =
                accessibleWindows[matchedIndex]

            let frame = matchedWindow.frame

            // Retrieve the actual Accessibility title.
            let windowTitle = matchedWindow.title

            // MARK: Normalise Coordinates

            let normalisedX =
                (frame.minX - screenBounds.minX)
                / screenBounds.width

            let normalisedY =
                (frame.minY - screenBounds.minY)
                / screenBounds.height

            let normalisedWidth =
                frame.width / screenBounds.width

            let normalisedHeight =
                frame.height / screenBounds.height

            // MARK: Create Workspace Window

            let capturedWindow = WorkspaceWindow(

                applicationName: applicationName,

                bundleIdentifier: bundleIdentifier,

                description: windowTitle,

                x: normalisedX,

                y: normalisedY,

                width: normalisedWidth,

                height: normalisedHeight,

                zIndex: capturedWindows.count
            )

            capturedWindows.append(capturedWindow)

            // MARK: Capture Diagnostics

            print("""

            ---------- CAPTURED WINDOW ----------

            Application: \(applicationName)
            Bundle ID: \(bundleIdentifier)
            PID: \(ownerPID)

            Window title: \(windowTitle)

            X: \(frame.minX)
            Y: \(frame.minY)

            Width: \(frame.width)
            Height: \(frame.height)

            Normalised X: \(normalisedX)
            Normalised Y: \(normalisedY)

            Normalised width: \(normalisedWidth)
            Normalised height: \(normalisedHeight)

            Z-index: \(capturedWindow.zIndex)

            -------------------------------------
            """)

            if windowTitle.isEmpty {

                print(
                    "WARNING: \(applicationName) " +
                    "has an empty Accessibility title."
                )
            }
        }

        print("\n========================================")
        print("WORKSPACE CAPTURE COMPLETE")
        print("Windows captured: \(capturedWindows.count)")
        print("Applications inspected: \(windowCache.count)")
        print("========================================\n")

        return capturedWindows
    }

    // MARK: - Retrieve Accessibility Windows

    private static func getAccessibilityWindows(
        pid: pid_t,
        applicationName: String
    ) -> [AccessibleWindow] {

        let appElement = AXUIElementCreateApplication(pid)

        // Limit the waiting time for an unresponsive application.
        AXUIElementSetMessagingTimeout(appElement, 0.5)

        var windowsValue: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            appElement,
            kAXWindowsAttribute as CFString,
            &windowsValue
        )

        guard result == .success,
              let windows = windowsValue as? [AXUIElement]
        else {

            print("""
            Failed to retrieve Accessibility windows.
            Application: \(applicationName)
            AX error: \(result.rawValue)
            """)

            return []
        }

        print(
            "[\(applicationName)] " +
            "\(windows.count) Accessibility windows detected."
        )

        var accessibleWindows: [AccessibleWindow] = []

        for window in windows {

            // Ignore minimised windows.
            if isWindowMinimised(window) {
                continue
            }

            // Retrieve position and size from Accessibility.
            guard let position = getWindowPosition(window),
                  let size = getWindowSize(window)
            else {

                print(
                    "Could not retrieve frame for " +
                    "\(applicationName)"
                )

                continue
            }

            guard position.x.isFinite,
                  position.y.isFinite,
                  size.width.isFinite,
                  size.height.isFinite,
                  size.width > 0,
                  size.height > 0 else {

                continue
            }

            let frame = CGRect(
                origin: position,
                size: size
            )

            let title = getWindowTitle(window)

            let accessibleWindow = AccessibleWindow(
                title: title,
                frame: frame
            )

            accessibleWindows.append(accessibleWindow)
        }

        return accessibleWindows
    }

    // MARK: - Match Core Graphics and Accessibility Windows

    private static func findMatchingWindow(
        bounds: CGRect,
        windows: [AccessibleWindow],
        usedIndices: Set<Int>
    ) -> Int? {

        var bestIndex: Int?

        var bestDifference = CGFloat.greatestFiniteMagnitude

        // Allow small frame differences between APIs.
        let tolerance: CGFloat = 5

        for (index, window) in windows.enumerated() {

            // Do not reuse a previously matched window.
            guard !usedIndices.contains(index) else {
                continue
            }

            let frame = window.frame

            let xDifference = abs(
                frame.minX - bounds.minX
            )

            let yDifference = abs(
                frame.minY - bounds.minY
            )

            let widthDifference = abs(
                frame.width - bounds.width
            )

            let heightDifference = abs(
                frame.height - bounds.height
            )

            // Ignore windows with substantially different frames.
            guard xDifference <= tolerance,
                  yDifference <= tolerance,
                  widthDifference <= tolerance,
                  heightDifference <= tolerance else {

                continue
            }

            let totalDifference =
                xDifference +
                yDifference +
                widthDifference +
                heightDifference

            if totalDifference < bestDifference {

                bestDifference = totalDifference

                bestIndex = index
            }
        }

        return bestIndex
    }

    // MARK: - Get Window Title

    private static func getWindowTitle(
        _ window: AXUIElement
    ) -> String {

        var titleValue: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXTitleAttribute as CFString,
            &titleValue
        )

        guard result == .success,
              let title = titleValue as? String
        else {
            return ""
        }

        return title
    }

    // MARK: - Get Window Position

    private static func getWindowPosition(
        _ window: AXUIElement
    ) -> CGPoint? {

        var positionValue: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXPositionAttribute as CFString,
            &positionValue
        )

        guard result == .success,
              let positionValue,
              CFGetTypeID(positionValue) ==
                AXValueGetTypeID()
        else {
            return nil
        }

        var position = CGPoint.zero

        guard AXValueGetValue(
            positionValue as! AXValue,
            .cgPoint,
            &position
        ) else {
            return nil
        }

        return position
    }

    // MARK: - Get Window Size

    private static func getWindowSize(
        _ window: AXUIElement
    ) -> CGSize? {

        var sizeValue: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXSizeAttribute as CFString,
            &sizeValue
        )

        guard result == .success,
              let sizeValue,
              CFGetTypeID(sizeValue) ==
                AXValueGetTypeID()
        else {
            return nil
        }

        var size = CGSize.zero

        guard AXValueGetValue(
            sizeValue as! AXValue,
            .cgSize,
            &size
        ) else {
            return nil
        }

        return size
    }

    // MARK: - Check Minimised State

    private static func isWindowMinimised(
        _ window: AXUIElement
    ) -> Bool {

        var minimisedValue: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXMinimizedAttribute as CFString,
            &minimisedValue
        )

        guard result == .success else {
            return false
        }

        return minimisedValue as? Bool ?? false
    }
}

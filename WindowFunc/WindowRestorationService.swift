//
//  WindowRestorationService.swift
//  WorkspaceManager
//
//  Created by Kyle Cheong on 30/12/2026.
//

import AppKit
import ApplicationServices
import CoreGraphics

// MARK: - Window Restoration Service

@MainActor
final class WindowRestorationService {

    private var restorationTask: Task<Void, Never>?

    // MARK: - Restore Workspace

    func restore(workspace: Workspace) {

        // Prevent overlapping restoration requests.
        guard restorationTask == nil else {

            print("Workspace restoration already in progress.")
            return
        }

        print("\n========================================")
        print("RESTORING WORKSPACE")
        print("========================================")

        print("Workspace: \(workspace.name)")
        print("Saved windows: \(workspace.windows.count)")
        print("Application path: \(Bundle.main.bundleURL.path)")
        print("Accessibility trusted: \(AXIsProcessTrusted())")

        // Check Accessibility permissions.
        guard AXIsProcessTrusted() else {

            print("ERROR: Accessibility permission required.")
            return
        }

        // Exclude WorkspaceManager itself.
        let windows = workspace.windows.filter {

            !$0.bundleIdentifier.isEmpty &&
            $0.bundleIdentifier != Bundle.main.bundleIdentifier
        }

        guard !windows.isEmpty else {

            print("No windows available to restore.")
            return
        }

        // Group windows by application.
        let groupedWindows = Dictionary(
            grouping: windows,
            by: { $0.bundleIdentifier }
        )

        // Prepare applications from back to front.
        let applications = groupedWindows.keys.sorted {

            let firstZIndex =
                groupedWindows[$0]?.map(\.zIndex).max() ?? 0

            let secondZIndex =
                groupedWindows[$1]?.map(\.zIndex).max() ?? 0

            return firstZIndex > secondZIndex
        }

        print("Applications: \(applications.count)")
        print("Windows: \(windows.count)")

        restorationTask = Task {

            defer {
                restorationTask = nil
            }

            let worker = WindowRestorationWorker()

            // MARK: Phase 1 - Prepare and Restore Applications

            for bundleID in applications {

                guard !Task.isCancelled else {
                    return
                }

                guard let savedWindows =
                        groupedWindows[bundleID] else {
                    continue
                }

                guard let application = await openApplication(
                    bundleID: bundleID
                ) else {
                    continue
                }

                let pid = application.processIdentifier

                let name =
                    application.localizedName ?? bundleID

                // Convert model objects into immutable snapshots.
                let snapshots = savedWindows.map {

                    SavedWindowSnapshot(
                        applicationName: $0.applicationName,
                        title: $0.description,
                        x: CGFloat($0.x),
                        y: CGFloat($0.y),
                        width: CGFloat($0.width),
                        height: CGFloat($0.height),
                        zIndex: $0.zIndex
                    )
                }

                // Restore application windows without blocking UI.
                await worker.restoreWindows(
                    snapshots,
                    pid: pid,
                    applicationName: name
                )
            }

            guard !Task.isCancelled else {
                return
            }

            // MARK: Phase 2 - Restore Z-Index

            await worker.restoreStackingOrder()

            print("\n========================================")
            print("WORKSPACE RESTORATION FINISHED")
            print("========================================\n")
        }
    }

    // MARK: - Open Application

    private func openApplication(
        bundleID: String
    ) async -> NSRunningApplication? {

        // Use the existing application when possible.
        if let runningApplication = NSRunningApplication
            .runningApplications(
                withBundleIdentifier: bundleID
            )
            .first(where: { !$0.isTerminated }) {

            print("\nAlready running: \(bundleID)")

            if runningApplication.isHidden {
                runningApplication.unhide()
            }

            // A running application may have no open windows.
            let pid = runningApplication.processIdentifier

            let hasWindows = await WindowRestorationWorker
                .hasAccessibleWindows(pid: pid)

            if hasWindows {
                return runningApplication
            }

            print("Requesting application reopen: \(bundleID)")
        }

        // Locate the installed application.
        guard let appURL = NSWorkspace.shared.urlForApplication(
            withBundleIdentifier: bundleID
        ) else {

            print("Application not installed: \(bundleID)")
            return nil
        }

        let configuration = NSWorkspace.OpenConfiguration()

        // Avoid unnecessary foreground switching.
        configuration.activates = false

        // Avoid creating duplicate application instances.
        configuration.createsNewApplicationInstance = false

        do {

            let application = try await NSWorkspace.shared
                .openApplication(
                    at: appURL,
                    configuration: configuration
                )

            print("Opened application: \(bundleID)")

            if application.isHidden {
                application.unhide()
            }

            return application

        } catch {

            print("Failed to open application: \(bundleID)")
            print(error.localizedDescription)

            return nil
        }
    }
}

// MARK: - Saved Window Snapshot

private struct SavedWindowSnapshot: Sendable {

    let applicationName: String
    let title: String

    let x: CGFloat
    let y: CGFloat

    let width: CGFloat
    let height: CGFloat

    let zIndex: Int
}

// MARK: - Accessibility Restoration Worker

private actor WindowRestorationWorker {

    // MARK: - Restored Window Tracking

    private struct RestoredWindow {

        let element: AXUIElement

        let pid: pid_t

        let applicationName: String

        let title: String

        let zIndex: Int
    }

    private var restoredWindows: [RestoredWindow] = []

    private let tolerance: CGFloat = 2

    // MARK: - Check Existing Windows

    nonisolated static func hasAccessibleWindows(
        pid: pid_t
    ) async -> Bool {

        await Task.detached(priority: .userInitiated) {

            let appElement = AXUIElementCreateApplication(pid)

            AXUIElementSetMessagingTimeout(
                appElement,
                0.5
            )

            var value: CFTypeRef?

            let result = AXUIElementCopyAttributeValue(
                appElement,
                kAXWindowsAttribute as CFString,
                &value
            )

            guard result == .success,
                  let windows = value as? [AXUIElement]
            else {
                return false
            }

            return !windows.isEmpty

        }.value
    }

    // MARK: - Restore Application Windows

    func restoreWindows(
        _ savedWindows: [SavedWindowSnapshot],
        pid: pid_t,
        applicationName: String
    ) async {

        print("\n----------------------------------------")
        print("RESTORING: \(applicationName)")
        print("----------------------------------------")

        let appElement = AXUIElementCreateApplication(pid)

        AXUIElementSetMessagingTimeout(
            appElement,
            0.75
        )

        // Wait for application windows.
        let actualWindows = await waitForWindows(
            appElement: appElement,
            expectedCount: savedWindows.count,
            applicationName: applicationName
        )

        guard !Task.isCancelled else {
            return
        }

        guard !actualWindows.isEmpty else {

            print("No accessible windows for \(applicationName)")
            return
        }

        print("Saved windows: \(savedWindows.count)")
        print("Available windows: \(actualWindows.count)")

        // Read window titles once.
        let actualTitles = actualWindows.map {
            getWindowTitle($0)
        }

        var usedIndices = Set<Int>()

        var matches: [(SavedWindowSnapshot, Int)] = []

        var unmatched: [SavedWindowSnapshot] = []

        // MARK: First Pass - Exact Title Matching

        for savedWindow in savedWindows {

            let savedTitle = savedWindow.title
                .trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

            guard !savedTitle.isEmpty else {

                unmatched.append(savedWindow)
                continue
            }

            if let index = actualWindows.indices.first(
                where: {

                    !usedIndices.contains($0) &&

                    actualTitles[$0]
                        .trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ) == savedTitle
                }
            ) {

                usedIndices.insert(index)

                matches.append(
                    (savedWindow, index)
                )

                print("Exact title match: \(savedTitle)")

            } else {

                unmatched.append(savedWindow)
            }
        }

        // MARK: Second Pass - Fallback Matching

        for savedWindow in unmatched {

            let remainingIndices = actualWindows.indices.filter {
                !usedIndices.contains($0)
            }

            guard !remainingIndices.isEmpty else {

                print("Missing window: \(savedWindow.title)")
                continue
            }

            let index: Int

            if remainingIndices.count == 1 {

                index = remainingIndices[0]

            } else {

                // Prefer the most similar existing frame when
                // several titles are unavailable or have changed.
                let targetFrame = calculateTargetFrame(
                    savedWindow
                )

                index = remainingIndices.min {

                    frameDifference(
                        window: actualWindows[$0],
                        target: targetFrame
                    ) < frameDifference(
                        window: actualWindows[$1],
                        target: targetFrame
                    )

                } ?? remainingIndices[0]
            }

            usedIndices.insert(index)

            matches.append(
                (savedWindow, index)
            )

            print("Fallback match: \(actualTitles[index])")
        }

        // Restore backmost windows first within this application.
        matches.sort {
            $0.0.zIndex > $1.0.zIndex
        }

        // MARK: Apply Window Frames

        for (savedWindow, index) in matches {

            guard !Task.isCancelled else {
                return
            }

            let window = actualWindows[index]

            await applyWindowFrame(
                savedWindow: savedWindow,
                window: window
            )

            // Store the Accessibility element for global stacking.
            restoredWindows.append(

                RestoredWindow(
                    element: window,
                    pid: pid,
                    applicationName: applicationName,
                    title: actualTitles[index],
                    zIndex: savedWindow.zIndex
                )
            )
        }
    }

    // MARK: - Adaptive Window Polling

    private func waitForWindows(
        appElement: AXUIElement,
        expectedCount: Int,
        applicationName: String
    ) async -> [AXUIElement] {

        let startTime =
            ProcessInfo.processInfo.systemUptime

        let timeout: TimeInterval = 8.0

        var availableWindows: [AXUIElement] = []

        var firstWindowTime: TimeInterval?

        var attempt = 0

        while ProcessInfo.processInfo.systemUptime
                - startTime < timeout {

            guard !Task.isCancelled else {
                return []
            }

            attempt += 1

            var value: CFTypeRef?

            let result = AXUIElementCopyAttributeValue(
                appElement,
                kAXWindowsAttribute as CFString,
                &value
            )

            let elapsed =
                ProcessInfo.processInfo.systemUptime
                - startTime

            if result == .success,
               let windows = value as? [AXUIElement] {

                availableWindows = windows

                if !windows.isEmpty {

                    if firstWindowTime == nil {
                        firstWindowTime = elapsed
                    }

                    // Windows are ready.
                    if windows.count >= expectedCount {

                        print("""
                        [\(applicationName)] Windows ready.
                        Count: \(windows.count)
                        Time: \(String(format: "%.3f", elapsed))s
                        """)

                        return windows
                    }

                    // Avoid excessive waiting for missing windows.
                    if let firstWindowTime,
                       elapsed - firstWindowTime >= 0.75 {

                        print(
                            "Restoring available windows " +
                            "for \(applicationName)"
                        )

                        return windows
                    }

                } else {

                    firstWindowTime = nil
                }

            } else if attempt == 1 || attempt % 10 == 0 {

                print(
                    "[\(applicationName)] AX error: " +
                    "\(result.rawValue)"
                )
            }

            // Poll more frequently when launching.
            if elapsed < 0.5 {

                await pause(milliseconds: 25)

            } else if elapsed < 2 {

                await pause(milliseconds: 50)

            } else {

                await pause(milliseconds: 150)
            }
        }

        print("Window search timed out: \(applicationName)")

        return availableWindows
    }

    // MARK: - Calculate Target Frame

    private func calculateTargetFrame(
        _ savedWindow: SavedWindowSnapshot
    ) -> CGRect {

        let screenBounds = CGDisplayBounds(
            CGMainDisplayID()
        )

        return CGRect(

            x: screenBounds.minX +
                savedWindow.x * screenBounds.width,

            y: screenBounds.minY +
                savedWindow.y * screenBounds.height,

            width: savedWindow.width *
                screenBounds.width,

            height: savedWindow.height *
                screenBounds.height
        )
    }

    // MARK: - Apply Window Frame

    private func applyWindowFrame(
        savedWindow: SavedWindowSnapshot,
        window: AXUIElement
    ) async {

        let targetFrame = calculateTargetFrame(
            savedWindow
        )

        guard targetFrame.width > 0,
              targetFrame.height > 0,
              targetFrame.width.isFinite,
              targetFrame.height.isFinite,
              targetFrame.minX.isFinite,
              targetFrame.minY.isFinite
        else {

            print("Invalid window frame.")
            return
        }

        print("\nRestoring: \(savedWindow.applicationName)")
        print("Title: \(getWindowTitle(window))")
        print("Target frame: \(targetFrame)")
        print("Saved z-index: \(savedWindow.zIndex)")

        // Only unminimise if currently minimised.
        if isWindowMinimised(window) {

            AXUIElementSetAttributeValue(
                window,
                kAXMinimizedAttribute as CFString,
                kCFBooleanFalse
            )

            await pause(milliseconds: 100)
        }

        // Skip unnecessary window operations.
        if let currentFrame = getWindowFrame(window),
           framesMatch(currentFrame, targetFrame) {

            print("Window already positioned correctly.")
            return
        }

        var targetPosition = targetFrame.origin

        var targetSize = targetFrame.size

        guard let positionValue = AXValueCreate(
            .cgPoint,
            &targetPosition
        ),
        let sizeValue = AXValueCreate(
            .cgSize,
            &targetSize
        ) else {

            print("Failed to create Accessibility values.")
            return
        }

        // Apply frame and retry if the application overrides it.
        for attempt in 1...3 {

            guard !Task.isCancelled else {
                return
            }

            let currentFrame = getWindowFrame(window)

            // Move only when required.
            if currentFrame == nil ||
                !positionsMatch(
                    currentFrame?.origin ?? .zero,
                    targetPosition
                ) {

                setWindowAttribute(
                    window,
                    attribute: kAXPositionAttribute,
                    value: positionValue
                )
            }

            // Resize only when required.
            if currentFrame == nil ||
                !sizesMatch(
                    currentFrame?.size ?? .zero,
                    targetSize
                ) {

                setWindowAttribute(
                    window,
                    attribute: kAXSizeAttribute,
                    value: sizeValue
                )
            }

            // Give the application time to update its frame.
            await pause(milliseconds: attempt == 1 ? 50 : 120)

            guard let actualFrame = getWindowFrame(window)
            else {

                print("Unable to read restored frame.")
                continue
            }

            if framesMatch(actualFrame, targetFrame) {

                print("Frame restored successfully.")
                print("Actual frame: \(actualFrame)")

                return
            }

            print("""
            Frame mismatch -- attempt \(attempt)
            Target: \(targetFrame)
            Actual: \(actualFrame)
            """)
        }

        print(
            "Window frame may be constrained by " +
            "\(savedWindow.applicationName)"
        )
    }

    // MARK: - Restore Global Z-Index

    func restoreStackingOrder() async {

        print("\n========================================")
        print("RESTORING WINDOW STACKING ORDER")
        print("========================================")

        guard !restoredWindows.isEmpty else {

            print("No windows available for stacking.")
            return
        }

        // Core Graphics captures front-to-back.
        // Raise windows in reverse order.
        let orderedWindows = restoredWindows.sorted {
            $0.zIndex > $1.zIndex
        }

        // Skip stacking operations if already correct.
        if stackingOrderMatches(orderedWindows) == true {

            print("Window stacking order already correct.")
            return
        }

        // MARK: First Pass - Raise Without Activation

        // Avoid switching application focus unnecessarily.
        for restoredWindow in orderedWindows {

            guard !Task.isCancelled else {
                return
            }

            raiseWindow(restoredWindow)
        }

        // Allow the Window Server to apply the ordering.
        await pause(milliseconds: 60)

        let firstVerification = stackingOrderMatches(
            orderedWindows
        )

        if firstVerification == true {

            print("Stacking order restored successfully.")
            return
        }

        // MARK: Second Pass - Application Activation

        // Some applications require foreground activation
        // before their windows can be raised globally.
        print("Attempting foreground-assisted stacking.")

        var previousPID: pid_t?

        for restoredWindow in orderedWindows {

            guard !Task.isCancelled else {
                return
            }

            // Only activate when switching applications.
            if previousPID != restoredWindow.pid {

                let appElement = AXUIElementCreateApplication(
                    restoredWindow.pid
                )

                let activationResult =
                    AXUIElementSetAttributeValue(
                        appElement,
                        kAXFrontmostAttribute as CFString,
                        kCFBooleanTrue
                    )

                if activationResult != .success {

                    print(
                        "Activation failed for " +
                        "\(restoredWindow.applicationName): " +
                        "\(activationResult.rawValue)"
                    )
                }

                previousPID = restoredWindow.pid

                await pause(milliseconds: 40)
            }

            raiseWindow(restoredWindow)
        }

        await pause(milliseconds: 80)

        // Verify stacking order where possible.
        if let correct = stackingOrderMatches(
            orderedWindows
        ) {

            if correct {

                print("Z-index restored successfully.")

            } else {

                print(
                    "Some windows could not be placed " +
                    "in the requested stacking order."
                )
            }

        } else {

            print(
                "Stacking applied, but exact order " +
                "could not be verified."
            )
        }

        print("========================================")
    }

    // MARK: - Raise Individual Window

    private func raiseWindow(
        _ restoredWindow: RestoredWindow
    ) {

        let result = AXUIElementPerformAction(
            restoredWindow.element,
            kAXRaiseAction as CFString
        )

        if result == .success {

            print("""
            Raised: \(restoredWindow.applicationName)
            Title: \(restoredWindow.title)
            Z-index: \(restoredWindow.zIndex)
            """)

        } else {

            print("""
            Failed to raise window.
            Application: \(restoredWindow.applicationName)
            AX error: \(result.rawValue)
            """)
        }
    }

    // MARK: - Verify Global Stacking Order

    private func stackingOrderMatches(
        _ orderedWindows: [RestoredWindow]
    ) -> Bool? {

        guard let windowList = CGWindowListCopyWindowInfo(
            .optionOnScreenOnly,
            kCGNullWindowID
        ) as? [[String: Any]] else {

            return nil
        }

        // Convert expected order back to front-to-back.
        let expectedWindows = orderedWindows.reversed()

        var previousIndex = -1

        for restoredWindow in expectedWindows {

            guard let actualFrame = getWindowFrame(
                restoredWindow.element
            ) else {

                return nil
            }

            var matchingIndices: [Int] = []

            for (index, info) in windowList.enumerated() {

                guard
                    let pid = info[
                        kCGWindowOwnerPID as String
                    ] as? pid_t,

                    pid == restoredWindow.pid,

                    let layer = info[
                        kCGWindowLayer as String
                    ] as? Int,

                    layer == 0,

                    let bounds = info[
                        kCGWindowBounds as String
                    ] as? [String: Any],

                    let frame = CGRect(
                        dictionaryRepresentation:
                            bounds as CFDictionary
                    )

                else {
                    continue
                }

                if framesMatch(frame, actualFrame) {

                    matchingIndices.append(index)
                }
            }

            // Identical frames cannot be distinguished
            // reliably using only PID and geometry.
            guard matchingIndices.count == 1,
                  let currentIndex = matchingIndices.first
            else {

                return nil
            }

            if currentIndex <= previousIndex {

                return false
            }

            previousIndex = currentIndex
        }

        return true
    }

    // MARK: - Get Window Title

    private func getWindowTitle(
        _ window: AXUIElement
    ) -> String {

        var value: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXTitleAttribute as CFString,
            &value
        )

        guard result == .success else {
            return ""
        }

        return value as? String ?? ""
    }

    // MARK: - Get Window Frame

    private func getWindowFrame(
        _ window: AXUIElement
    ) -> CGRect? {

        guard let position = getWindowPosition(window),
              let size = getWindowSize(window)
        else {

            return nil
        }

        return CGRect(
            origin: position,
            size: size
        )
    }

    // MARK: - Get Window Position

    private func getWindowPosition(
        _ window: AXUIElement
    ) -> CGPoint? {

        var value: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXPositionAttribute as CFString,
            &value
        )

        guard result == .success,
              let value,
              CFGetTypeID(value) == AXValueGetTypeID()
        else {

            return nil
        }

        var position = CGPoint.zero

        guard AXValueGetValue(
            value as! AXValue,
            .cgPoint,
            &position
        ) else {

            return nil
        }

        return position
    }

    // MARK: - Get Window Size

    private func getWindowSize(
        _ window: AXUIElement
    ) -> CGSize? {

        var value: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXSizeAttribute as CFString,
            &value
        )

        guard result == .success,
              let value,
              CFGetTypeID(value) == AXValueGetTypeID()
        else {

            return nil
        }

        var size = CGSize.zero

        guard AXValueGetValue(
            value as! AXValue,
            .cgSize,
            &size
        ) else {

            return nil
        }

        return size
    }

    // MARK: - Check Minimised State

    private func isWindowMinimised(
        _ window: AXUIElement
    ) -> Bool {

        var value: CFTypeRef?

        let result = AXUIElementCopyAttributeValue(
            window,
            kAXMinimizedAttribute as CFString,
            &value
        )

        guard result == .success else {
            return false
        }

        return value as? Bool ?? false
    }

    // MARK: - Set Accessibility Attribute

    @discardableResult
    private func setWindowAttribute(
        _ window: AXUIElement,
        attribute: String,
        value: CFTypeRef
    ) -> Bool {

        var settable: DarwinBoolean = false

        let checkResult = AXUIElementIsAttributeSettable(
            window,
            attribute as CFString,
            &settable
        )

        guard checkResult == .success,
              settable.boolValue else {

            print("Attribute unavailable: \(attribute)")

            return false
        }

        let result = AXUIElementSetAttributeValue(
            window,
            attribute as CFString,
            value
        )

        guard result == .success else {

            print(
                "Failed to update \(attribute): " +
                "\(result.rawValue)"
            )

            return false
        }

        return true
    }

    // MARK: - Frame Comparison

    private func framesMatch(
        _ first: CGRect,
        _ second: CGRect
    ) -> Bool {

        positionsMatch(
            first.origin,
            second.origin
        ) &&

        sizesMatch(
            first.size,
            second.size
        )
    }

    // MARK: - Position Comparison

    private func positionsMatch(
        _ first: CGPoint,
        _ second: CGPoint
    ) -> Bool {

        abs(first.x - second.x) <= tolerance &&

        abs(first.y - second.y) <= tolerance
    }

    // MARK: - Size Comparison

    private func sizesMatch(
        _ first: CGSize,
        _ second: CGSize
    ) -> Bool {

        abs(first.width - second.width) <= tolerance &&

        abs(first.height - second.height) <= tolerance
    }

    // MARK: - Frame Matching Score

    private func frameDifference(
        window: AXUIElement,
        target: CGRect
    ) -> CGFloat {

        guard let frame = getWindowFrame(window) else {

            return .greatestFiniteMagnitude
        }

        return
            abs(frame.minX - target.minX) +

            abs(frame.minY - target.minY) +

            abs(frame.width - target.width) +

            abs(frame.height - target.height)
    }

    // MARK: - Non-Blocking Delay

    private func pause(
        milliseconds: UInt64
    ) async {

        try? await Task.sleep(
            nanoseconds: milliseconds * 1_000_000
        )
    }
}

import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController!
    private var settingsWindow: NSWindow?
    private var globalHotKeyMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusBarController = StatusBarController()
        statusBarController.onSettingsRequested = { [weak self] in
            self?.openSettings()
        }
        setupGlobalHotKey()
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let monitor = globalHotKeyMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }

    // MARK: - Settings Window

    func openSettings() {
        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let settingsView = SettingsView()
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 320),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "HideMenu Settings"
        window.contentView = NSHostingView(rootView: settingsView)
        window.center()
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        settingsWindow = window
    }

    // MARK: - Global Hot Key

    private func setupGlobalHotKey() {
        let settings = SettingsManager.shared
        guard settings.globalShortcutEnabled else { return }

        // Cmd+Shift+B to toggle
        globalHotKeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard settings.globalShortcutEnabled else { return }
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 11 { // B key
                self?.statusBarController.toggle()
            }
        }
    }
}

// MARK: - NSWindowDelegate

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        settingsWindow = nil
        // Re-setup hotkey in case setting changed
        if let monitor = globalHotKeyMonitor {
            NSEvent.removeMonitor(monitor)
            globalHotKeyMonitor = nil
        }
        setupGlobalHotKey()
    }
}

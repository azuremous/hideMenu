import AppKit
import Combine

final class StatusBarController {
    private var toggleItem: NSStatusItem!
    private var separatorItem: NSStatusItem!
    private let settings = SettingsManager.shared
    private var cancellables = Set<AnyCancellable>()
    private var autoHideTimer: Timer?

    private let collapsedLength: CGFloat = 10000
    private let separatorLength: CGFloat = 20
    private let hiddenSeparatorLength: CGFloat = 0

    var isCollapsed: Bool {
        separatorItem.length == collapsedLength
    }

    var onSettingsRequested: (() -> Void)?

    init() {
        setupStatusItems()
        bindSettings()

        print("[HideMenu] Init complete — isCollapsed=\(isCollapsed), collapseOnLaunch=\(settings.collapseOnLaunch)")

        if settings.collapseOnLaunch {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.collapse()
            }
        }
    }

    deinit {
        autoHideTimer?.invalidate()
    }

    // MARK: - Setup

    private func setupStatusItems() {
        // Toggle item created FIRST → appears to the RIGHT (closer to system tray)
        // This ensures it stays visible when separator expands to push items left
        toggleItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        toggleItem.button?.image = NSImage(
            systemSymbolName: "chevron.left",
            accessibilityDescription: "Toggle hidden menu items"
        )
        toggleItem.button?.target = self
        toggleItem.button?.action = #selector(toggleClicked(_:))
        toggleItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])

        // Separator item created SECOND → appears to the LEFT of toggle
        // When its length expands to 10000, everything to its left gets pushed off-screen
        separatorItem = NSStatusBar.system.statusItem(withLength: separatorLength)

        if settings.showSeparator {
            separatorItem.button?.title = "|"
        }

        print("[HideMenu] Setup complete — toggle and separator created")
    }

    private func bindSettings() {
        settings.$showSeparator
            .dropFirst()
            .sink { [weak self] show in
                guard let self, !self.isCollapsed else { return }
                self.separatorItem.button?.title = show ? "|" : ""
                self.separatorItem.length = show ? self.separatorLength : self.hiddenSeparatorLength
            }
            .store(in: &cancellables)

        settings.$autoHideEnabled
            .dropFirst()
            .sink { [weak self] enabled in
                if !enabled {
                    self?.autoHideTimer?.invalidate()
                    self?.autoHideTimer = nil
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Actions

    @objc private func toggleClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else {
            toggle()
            return
        }

        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            toggle()
        }
    }

    func toggle() {
        if isCollapsed {
            expand()
        } else {
            collapse()
        }
    }

    func collapse() {
        separatorItem.length = collapsedLength
        updateToggleIcon(collapsed: true)
        print("[HideMenu] Collapsed")
    }

    func expand() {
        let targetLength: CGFloat = settings.showSeparator ? separatorLength : hiddenSeparatorLength
        separatorItem.length = targetLength
        if settings.showSeparator {
            separatorItem.button?.title = "|"
        }
        updateToggleIcon(collapsed: false)
        print("[HideMenu] Expanded")

        scheduleAutoHide()
    }

    private func updateToggleIcon(collapsed: Bool) {
        let symbolName = collapsed ? "chevron.right" : "chevron.left"
        let description = collapsed ? "Show hidden menu items" : "Hide menu items"
        toggleItem.button?.image = NSImage(
            systemSymbolName: symbolName,
            accessibilityDescription: description
        )
    }

    // MARK: - Auto Hide

    private func scheduleAutoHide() {
        autoHideTimer?.invalidate()
        autoHideTimer = nil

        guard settings.autoHideEnabled else { return }

        autoHideTimer = Timer.scheduledTimer(withTimeInterval: settings.autoHideDelay, repeats: false) { [weak self] _ in
            self?.collapse()
        }
    }

    // MARK: - Context Menu

    private func showContextMenu() {
        let menu = NSMenu()

        let settingsMenuItem = NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ",")
        settingsMenuItem.target = self
        menu.addItem(settingsMenuItem)

        menu.addItem(NSMenuItem.separator())

        let quitMenuItem = NSMenuItem(title: "Quit HideMenu", action: #selector(quitApp), keyEquivalent: "q")
        quitMenuItem.target = self
        menu.addItem(quitMenuItem)

        toggleItem.menu = menu
        toggleItem.button?.performClick(nil)

        // Reset menu so left-click still works for toggle
        DispatchQueue.main.async { [weak self] in
            self?.toggleItem.menu = nil
        }
    }

    @objc private func openSettings() {
        onSettingsRequested?()
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}

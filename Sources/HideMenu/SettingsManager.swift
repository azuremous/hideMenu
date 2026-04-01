import Foundation
import Combine

final class SettingsManager: ObservableObject {
    static let shared = SettingsManager()

    private enum Keys {
        static let collapseOnLaunch = "collapseOnLaunch"
        static let showSeparator = "showSeparator"
        static let autoHideEnabled = "autoHideEnabled"
        static let autoHideDelay = "autoHideDelay"
        static let globalShortcutEnabled = "globalShortcutEnabled"
    }

    @Published var collapseOnLaunch: Bool {
        didSet { UserDefaults.standard.set(collapseOnLaunch, forKey: Keys.collapseOnLaunch) }
    }

    @Published var showSeparator: Bool {
        didSet { UserDefaults.standard.set(showSeparator, forKey: Keys.showSeparator) }
    }

    @Published var autoHideEnabled: Bool {
        didSet { UserDefaults.standard.set(autoHideEnabled, forKey: Keys.autoHideEnabled) }
    }

    /// Auto-hide delay in seconds
    @Published var autoHideDelay: Double {
        didSet { UserDefaults.standard.set(autoHideDelay, forKey: Keys.autoHideDelay) }
    }

    @Published var globalShortcutEnabled: Bool {
        didSet { UserDefaults.standard.set(globalShortcutEnabled, forKey: Keys.globalShortcutEnabled) }
    }

    private init() {
        let defaults = UserDefaults.standard

        // Register defaults
        defaults.register(defaults: [
            Keys.collapseOnLaunch: false,
            Keys.showSeparator: true,
            Keys.autoHideEnabled: false,
            Keys.autoHideDelay: 5.0,
            Keys.globalShortcutEnabled: false,
        ])

        self.collapseOnLaunch = defaults.bool(forKey: Keys.collapseOnLaunch)
        self.showSeparator = defaults.bool(forKey: Keys.showSeparator)
        self.autoHideEnabled = defaults.bool(forKey: Keys.autoHideEnabled)
        self.autoHideDelay = defaults.double(forKey: Keys.autoHideDelay)
        self.globalShortcutEnabled = defaults.bool(forKey: Keys.globalShortcutEnabled)
    }
}

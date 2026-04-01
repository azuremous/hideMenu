import Foundation
import ServiceManagement

final class LoginItemManager: ObservableObject {
    static let shared = LoginItemManager()

    @Published var isEnabled: Bool {
        didSet {
            if isEnabled {
                enableLoginItem()
            } else {
                disableLoginItem()
            }
        }
    }

    private init() {
        self.isEnabled = SMAppService.mainApp.status == .enabled
    }

    private func enableLoginItem() {
        do {
            try SMAppService.mainApp.register()
        } catch {
            print("Failed to enable login item: \(error)")
            isEnabled = false
        }
    }

    private func disableLoginItem() {
        do {
            try SMAppService.mainApp.unregister()
        } catch {
            print("Failed to disable login item: \(error)")
        }
    }
}

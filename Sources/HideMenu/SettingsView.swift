import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = SettingsManager.shared
    @ObservedObject private var loginItem = LoginItemManager.shared

    var body: some View {
        Form {
            Section("General") {
                Toggle("Collapse on launch", isOn: $settings.collapseOnLaunch)
                Toggle("Show separator line", isOn: $settings.showSeparator)
            }

            Section("Auto Hide") {
                Toggle("Auto-hide after expanding", isOn: $settings.autoHideEnabled)

                if settings.autoHideEnabled {
                    HStack {
                        Text("Delay:")
                        Slider(value: $settings.autoHideDelay, in: 1...30, step: 1)
                        Text("\(Int(settings.autoHideDelay))s")
                            .monospacedDigit()
                            .frame(width: 30, alignment: .trailing)
                    }
                }
            }

            Section("Shortcuts") {
                Toggle("Global shortcut (Cmd+Shift+B)", isOn: $settings.globalShortcutEnabled)
                    .help("Toggle menu bar items with Cmd+Shift+B from anywhere")
            }

            Section("System") {
                Toggle("Launch at login", isOn: $loginItem.isEnabled)
            }

            Section {
                HStack {
                    Spacer()
                    Text("Cmd+drag menu bar icons to rearrange them")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 380, height: 300)
    }
}

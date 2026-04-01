# HideMenu

A lightweight macOS menu bar item hider, inspired by [Bartender](https://www.macbartender.com/) and [Hidden Bar](https://github.com/dwarvesf/hidden).

**No permissions required. App Store compatible.**

---

## How It Works

HideMenu uses the "separator trick": a invisible NSStatusItem that expands to push icons off-screen.

1. Two items appear in your menu bar: a **toggle button** (◀) and a **separator** (|)
2. `Cmd+drag` any menu bar icon to the left of the separator
3. Click ◀ to hide those icons — click ▶ to show them again

No Accessibility permission. No Screen Recording permission. Just works.

## Features

- **Toggle** hidden items with a single click
- **Auto-hide** after a configurable delay (1–30s)
- **Launch at login** support
- **Global shortcut** (`Cmd+Shift+B`) to toggle from anywhere
- **Collapse on launch** option

## Requirements

- macOS 14 Sonoma or later
- Xcode Command Line Tools (`xcode-select --install`)

## Install

### Build from source

```bash
git clone https://github.com/YOUR_USERNAME/hideMenu.git
cd hideMenu
./build.sh
open /Applications/HideMenu.app
```

### Manual build

```bash
swift build -c release
```

## Usage

1. Launch `HideMenu.app`
2. `Cmd+drag` the icons you want to hide to the **left of the `|` separator**
3. Click **◀** to hide / **▶** to show
4. Right-click the toggle button to access **Settings** or **Quit**

## Settings

| Option | Description |
|--------|-------------|
| Collapse on launch | Automatically hide icons when app starts |
| Show separator line | Toggle visibility of the `\|` separator |
| Auto-hide after expanding | Re-hide icons after a set delay |
| Global shortcut | Toggle with `Cmd+Shift+B` from anywhere |
| Launch at login | Start HideMenu automatically on login |

## Project Structure

```
hideMenu/
├── Package.swift
├── Info.plist
├── build.sh                        # Builds .app and installs to /Applications
└── Sources/HideMenu/
    ├── HideMenuApp.swift           # @main entry point
    ├── AppDelegate.swift           # App lifecycle, settings window
    ├── StatusBarController.swift   # Core separator trick logic
    ├── SettingsManager.swift       # UserDefaults persistence
    ├── SettingsView.swift          # SwiftUI settings UI
    └── LoginItemManager.swift      # Launch at login (SMAppService)
```

## How the Separator Trick Works

```
Menu bar (right to left): [Clock][WiFi][...] | [◀] [|] [App3] [App2] [App1]
                                                          ^--- separator
After collapse:
[Clock][WiFi][...] | [▶]  [             10000px              ] [App3] [App2] [App1]
                                                                ^--- pushed off screen
```

Setting `separatorItem.length = 10000` makes the separator so wide that everything to its left gets pushed beyond the left edge of the screen.

## License

MIT

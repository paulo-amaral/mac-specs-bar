# MacSpecsBar: memory usage and disk space widgets for macOS and iOS

<img src="docs/icon.png" width="128" alt="MacSpecsBar app icon">

[![Build](https://github.com/paulo-amaral/mac-specs-bar/actions/workflows/build.yml/badge.svg)](https://github.com/paulo-amaral/mac-specs-bar/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/paulo-amaral/mac-specs-bar)](https://github.com/paulo-amaral/mac-specs-bar/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A tiny, native **system monitor** for Mac, iPhone and iPad. It shows **CPU usage, RAM memory usage, free disk space (storage), battery level, thermal state, chip or device model and OS version** in the macOS menu bar, in an iOS app and in **home screen and desktop widgets**. Written in Swift with SwiftUI, AppKit and WidgetKit. No dependencies, no network access, no data collection.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshot-dark.png">
  <img src="docs/screenshot-light.png" alt="MacSpecsBar menu card with chip, memory and disk usage, next to the small, medium and large macOS widgets (sample data)">
</picture>

## Features

| | macOS | iOS and iPadOS |
|---|---|---|
| CPU usage and core count | Yes | Yes |
| Memory usage (used, of total) | Yes | Yes |
| Battery level, charging state, low warning at 20% | Yes (MacBooks) | Yes |
| Thermal state | Yes | Yes |
| Uptime | Yes | No (Apple restricts boot time on iOS) |
| Free and total disk space, low space warning at 90% | Yes | Yes |
| System version | Yes | Yes |
| Chip name | Yes | Model identifier (iOS does not expose the chip name) |
| Small, medium and large widgets | Desktop and Notification Center | Home Screen |
| Menu bar extra, copy specs, Activity Monitor shortcut, Open at Login | Yes | Not applicable |

## Install on macOS

Requires macOS 14 or later.

### Build from source (recommended)

Needs Xcode.

```bash
git clone https://github.com/paulo-amaral/mac-specs-bar.git
cd mac-specs-bar
./build.sh
```

The app is installed in `~/Applications`.

### Download

Get `MacSpecsBar.zip` from the [latest release](https://github.com/paulo-amaral/mac-specs-bar/releases/latest) (Apple silicon), unzip it and move the app to Applications.

The release is ad-hoc signed and **not notarized**, so macOS blocks the first launch. To allow it, open System Settings, then Privacy & Security, and choose Open Anyway.

## Install on iPhone and iPad

Requires iOS or iPadOS 17 or later. There is no downloadable iOS app: Apple only installs signed apps, so you build it with your own Apple Account.

1. Open `DeviceSpecs.xcodeproj` in Xcode.
2. In **Signing & Capabilities**, select your team for both targets, `DeviceSpecs` and `DeviceSpecsWidget`. If Xcode reports that the bundle identifier is taken, change it in both targets; the widget identifier must start with the app identifier.
3. Choose your device and press Run.

To try it in the simulator only: `./build.sh ios`.

## How to add the widget

### macOS

1. Open MacSpecsBar once.
2. Control-click the desktop and choose **Edit Widgets**.
3. Search for **MacSpecsBar**.
4. Drag the small, medium or large widget to the desktop or to Notification Center.

The same steps are in the menu bar under **Add the Widget…**

### iPhone and iPad

1. Open the Specs app once.
2. Touch and hold an empty area of the Home Screen.
3. Tap **Edit**, then **Add Widget**.
4. Search for **Specs**.
5. Swipe to choose small, medium or large and tap **Add Widget**.

Widgets refresh about every 15 minutes, and iOS or macOS may delay it. Open the app or the menu for current values.

## Security

See [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)

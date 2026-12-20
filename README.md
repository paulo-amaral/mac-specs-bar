# MacSpecsBar: macOS menu bar app and widget for your Mac specs

[![Build](https://github.com/paulo-amaral/mac-specs-bar/actions/workflows/build.yml/badge.svg)](https://github.com/paulo-amaral/mac-specs-bar/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/paulo-amaral/mac-specs-bar)](https://github.com/paulo-amaral/mac-specs-bar/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A tiny, native system info tool for macOS. It shows your **chip, memory (RAM), macOS version and free disk space** in the menu bar and in a **desktop widget**. Written in Swift with SwiftUI, AppKit and WidgetKit. No dependencies, no network access, no data collection.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshot-dark.png">
  <img src="docs/screenshot-light.png" alt="MacSpecsBar menu card with chip, memory and disk usage, next to the small and medium macOS widgets (sample data)">
</picture>

## Features

- Menu bar extra with a disk usage bar and a low space warning at 90%
- Small and medium widgets for the desktop and Notification Center
- Copy all specs to the clipboard (Command-C)
- Shortcut to Storage settings
- Open at Login, on by default and switchable from the menu
- Light and dark mode

## Install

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

## Add the widget

Right-click the desktop, choose **Edit Widgets** and search for **MacSpecsBar**.

## Security

See [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)

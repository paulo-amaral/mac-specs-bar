import AppKit
import ServiceManagement
import SwiftUI
import WidgetKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "laptopcomputer", accessibilityDescription: "Mac specs")
        statusItem.button?.toolTip = "CPU, memory, disk, battery and system info"
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        statusItem.menu = menu

        // Only on first launch, so turning it off later is respected.
        if !UserDefaults.standard.bool(forKey: "didRegisterLoginItem") {
            do {
                try SMAppService.mainApp.register()
                UserDefaults.standard.set(true, forKey: "didRegisterLoginItem")
            } catch {
                NSLog("Login item registration failed: \(error)")
            }
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let card = NSHostingView(rootView: MenuCard(specs: .read()))
        card.frame.size = card.fittingSize
        let cardItem = NSMenuItem()
        cardItem.view = card
        menu.addItem(cardItem)
        menu.addItem(.separator())
        add(to: menu, "Copy Info", symbol: "doc.on.doc", action: #selector(copySpecs), key: "c")
        add(to: menu, "Open Activity Monitor", symbol: "waveform.path.ecg", action: #selector(openActivityMonitor), key: "")
        add(to: menu, "Open Storage Settings…", symbol: "internaldrive", action: #selector(openStorage), key: "")
        add(to: menu, "Add the Widget…", symbol: "widget.small", action: #selector(showWidgetHelp), key: "")
        menu.addItem(.separator())
        let login = add(to: menu, "Open at Login", action: #selector(toggleLogin), key: "")
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(withTitle: "Quit MacSpecsBar", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        WidgetCenter.shared.reloadAllTimelines()
    }

    @discardableResult
    private func add(to menu: NSMenu, _ title: String, symbol: String? = nil, action: Selector, key: String) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
        item.target = self
        item.image = symbol.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil) }
        return item
    }

    @objc private func copySpecs() {
        let specs = DeviceSpecs.read()
        NSPasteboard.general.clearContents()
        var lines = [
            specs.device,
            specs.system,
            "CPU: \(specs.cpuPercent) in use, \(specs.cores) cores",
            "Memory: \(specs.memoryUsed) used of \(specs.memoryTotal) (\(specs.memoryPercent))",
            "Disk: \(specs.diskFree) free of \(specs.diskTotal) (\(specs.diskPercent) used)",
            "Thermal state: \(specs.thermal)",
        ]
        if let battery = specs.batteryPercent { lines.append("Battery: \(battery)") }
        if let uptime = specs.uptime { lines.append("Uptime: \(uptime)") }
        NSPasteboard.general.setString(lines.joined(separator: "\n"), forType: .string)
    }

    @objc private func openActivityMonitor() {
        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Utilities/Activity Monitor.app"))
    }

    @objc private func openStorage() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.settings.Storage")!)
    }

    @objc private func showWidgetHelp() {
        let alert = NSAlert()
        alert.messageText = "Add the Widget"
        alert.informativeText = """
            1. Control-click the desktop and choose Edit Widgets.
            2. Search for MacSpecsBar.
            3. Drag the small, medium or large widget to the desktop or Notification Center.
            """
        NSApp.activate()
        alert.runModal()
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSAlert(error: error).runModal()
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()

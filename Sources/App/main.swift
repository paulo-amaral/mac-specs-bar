import AppKit
import ServiceManagement
import SwiftUI
import WidgetKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "laptopcomputer", accessibilityDescription: "Mac specs")
        statusItem.button?.toolTip = "Chip, memory usage, macOS version and free disk space"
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
        NSPasteboard.general.setString("""
            \(specs.device)
            Memory: \(specs.memoryUsed) used of \(specs.memoryTotal) (\(specs.memoryPercent))
            \(specs.system)
            Disk: \(specs.diskFree) free of \(specs.diskTotal) (\(specs.diskPercent) used)
            """, forType: .string)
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
            3. Drag the small or medium widget to the desktop or Notification Center.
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

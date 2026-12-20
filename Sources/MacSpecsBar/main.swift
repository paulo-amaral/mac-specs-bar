import AppKit
import ServiceManagement

let script = #"""
sysctl -n machdep.cpu.brand_string
echo "RAM: $(( $(sysctl -n hw.memsize)/1073741824 )) GB"
echo "macOS $(sw_vers -productVersion)"
df -h ~ | tail -1 | awk '{print "Disco: " $4 " livres de " $2 " (" $5 " usado)"}'
"""#

func specs() -> [String] {
    let process = Process()
    let pipe = Pipe()
    process.executableURL = URL(fileURLWithPath: "/bin/sh")
    process.arguments = ["-c", script]
    process.standardOutput = pipe
    do { try process.run() } catch { return ["Não foi possível ler os dados"] }
    let output = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return String(decoding: output, as: UTF8.self).split(separator: "\n").map(String.init)
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "laptopcomputer", accessibilityDescription: "Dados do Mac")
        statusItem.button?.toolTip = "Chip, memória, versão do macOS e espaço em disco"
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
        for line in specs() {
            menu.addItem(withTitle: line, action: nil, keyEquivalent: "")
        }
        menu.addItem(.separator())
        let login = menu.addItem(withTitle: "Abrir ao iniciar sessão", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(withTitle: "Encerrar", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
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

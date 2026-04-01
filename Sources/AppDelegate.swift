import AppKit
import Carbon
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popupManager = PopupManager.shared
    private var hotKeyRef: EventHotKeyRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon — menu bar only
        NSApp.setActivationPolicy(.accessory)

        setupMenuBar()
        registerGlobalHotKey()
    }

    // MARK: - Menu Bar

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "text.redline", accessibilityDescription: "Reframer")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Reframe Selected Text  ⌘⇧R", action: #selector(reframeAction), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())

        let modeMenu = NSMenu()
        for mode in ReframeMode.allCases {
            let item = NSMenuItem(title: mode.label, action: #selector(setMode(_:)), keyEquivalent: "")
            item.tag = mode.rawValue
            item.state = mode == Settings.shared.mode ? .on : .off
            modeMenu.addItem(item)
        }
        let modeItem = NSMenuItem(title: "Mode", action: nil, keyEquivalent: "")
        modeItem.submenu = modeMenu
        menu.addItem(modeItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "Quit Reframer", action: #selector(quit), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    // MARK: - Global Hot Key (⌘⇧R)

    private func registerGlobalHotKey() {
        // 'R' key = keycode 15, ⌘⇧ = cmdKey + shiftKey
        var hotKeyID = EventHotKeyID(signature: OSType(0x5246524D), id: 1) // "RFRM"
        let modifiers: UInt32 = UInt32(cmdKey | shiftKey)

        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

        let handler: EventHandlerUPP = { _, event, _ -> OSStatus in
            DispatchQueue.main.async {
                AppDelegate.handleHotKey()
            }
            return noErr
        }

        InstallEventHandler(GetApplicationEventTarget(), handler, 1, &eventType, nil, nil)
        RegisterEventHotKey(UInt32(15), modifiers, hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }

    static func handleHotKey() {
        Task { @MainActor in
            await ReframeController.shared.reframeSelectedText()
        }
    }

    // MARK: - Actions

    @objc private func reframeAction() {
        Task { @MainActor in
            await ReframeController.shared.reframeSelectedText()
        }
    }

    @objc private func setMode(_ sender: NSMenuItem) {
        guard let mode = ReframeMode(rawValue: sender.tag) else { return }
        Settings.shared.mode = mode
        // Update checkmarks
        if let menu = sender.menu {
            for item in menu.items {
                item.state = item.tag == mode.rawValue ? .on : .off
            }
        }
    }

    @objc private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        if #available(macOS 14.0, *) {
            NSApp.mainMenu?.items.first?.submenu?.items.first?.performAction()
        } else {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

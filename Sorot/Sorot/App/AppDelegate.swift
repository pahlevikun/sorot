import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?
    let coordinator = Coordinator()

    func applicationDidFinishLaunching(_ notification: Notification) {
        AppSettings.registerDefaults()
        setupStatusItem()
        coordinator.start()
        updateAccessibilityMenuItem()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(named: "MenuBarIcon")
            button.image?.isTemplate = true
        }
        rebuildMenu()
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(
            title: String(localized: "menu.settings"),
            action: #selector(openSettings),
            keyEquivalent: ","
        ))
        let accessibilityItem = NSMenuItem(
            title: String(localized: "menu.accessibility"),
            action: #selector(openAccessibility),
            keyEquivalent: ""
        )
        accessibilityItem.tag = 100
        menu.addItem(accessibilityItem)
        menu.addItem(NSMenuItem(
            title: String(localized: "menu.about"),
            action: #selector(showAbout),
            keyEquivalent: ""
        ))
        menu.addItem(NSMenuItem(
            title: String(localized: "menu.debugSelection"),
            action: #selector(debugSelection),
            keyEquivalent: ""
        ))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(
            title: String(localized: "menu.quit"),
            action: #selector(quit),
            keyEquivalent: "q"
        ))
        statusItem?.menu = menu
        updateAccessibilityMenuItem()
    }

    private func updateAccessibilityMenuItem() {
        guard let menu = statusItem?.menu,
              let item = menu.items.first(where: { $0.tag == 100 }) else { return }
        if !ModifierMonitor.hasAccessibilityPermission() {
            item.title = String(localized: "menu.accessibility.missing")
            item.attributedTitle = NSAttributedString(
                string: item.title,
                attributes: [.foregroundColor: NSColor.systemRed]
            )
        } else {
            item.title = String(localized: "menu.accessibility")
            item.attributedTitle = nil
        }
    }

    @objc private func openSettings() {
        if settingsWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 520, height: 460),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = String(localized: "settings.title")
            window.center()
            window.contentView = NSHostingView(rootView: SettingsView())
            settingsWindow = window
        }
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func openAccessibility() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func showAbout() {
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func debugSelection() {
        coordinator.printSelection()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

import AppKit
import SwiftUI

final class OverlayPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

enum OverlayPanelFactory {
    static func make() -> OverlayPanel {
        let panel = OverlayPanel(
            contentRect: .zero,
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .screenSaver
        panel.ignoresMouseEvents = true
        panel.hasShadow = false
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        return panel
    }
}

final class RingOverlay {
    private var panels: [CGDirectDisplayID: OverlayPanel] = [:]
    private var hosting: [CGDirectDisplayID: NSHostingView<RingView>] = [:]
    private var lastMarquee: CGRect?

    func show(tools: [any Tool], at cursor: CGPoint, on screen: NSScreen) {
        let displayID = screen.displayID
        let panel = panel(for: displayID)
        let viewPoint = ScreenCoordinates.viewPoint(cursor, in: screen)
        render(
            panel: panel,
            displayID: displayID,
            tools: tools,
            center: viewPoint,
            pointer: viewPoint,
            screen: screen,
            visible: true,
            highlighted: nil,
            running: nil,
            chosen: nil,
            marquee: lastMarquee
        )
        position(panel: panel, on: screen)
        panel.orderFrontRegardless()
        hideInactive(except: displayID)
    }

    func update(
        phase: RingPhase,
        cursor: CGPoint,
        pointer: CGPoint,
        tools: [any Tool],
        highlighted: Int?,
        running: Int?,
        chosen: Int?,
        visible: Bool
    ) {
        guard let screen = ScreenCoordinates.screen(for: cursor) else { return }
        let displayID = screen.displayID
        let panel = panel(for: displayID)
        let center = ScreenCoordinates.viewPoint(cursor, in: screen)
        let pointerView = ScreenCoordinates.viewPoint(pointer, in: screen)
        render(
            panel: panel,
            displayID: displayID,
            tools: tools,
            center: center,
            pointer: pointerView,
            screen: screen,
            visible: visible && phase != .idle,
            highlighted: highlighted,
            running: running,
            chosen: chosen,
            marquee: lastMarquee
        )
        position(panel: panel, on: screen)
        panel.orderFrontRegardless()
        hideInactive(except: displayID)
    }

    func setMarquee(_ rect: CGRect?, on screen: NSScreen) {
        lastMarquee = rect.map { convertMarquee($0, screen: screen) }
    }

    func hide() {
        lastMarquee = nil
        for panel in panels.values {
            panel.orderOut(nil)
        }
    }

    private func panel(for displayID: CGDirectDisplayID) -> OverlayPanel {
        if let existing = panels[displayID] { return existing }
        let panel = OverlayPanelFactory.make()
        panels[displayID] = panel
        return panel
    }

    private func position(panel: NSPanel, on screen: NSScreen) {
        panel.setFrame(screen.frame, display: false)
    }

    private func hideInactive(except displayID: CGDirectDisplayID) {
        for (id, panel) in panels where id != displayID {
            panel.orderOut(nil)
        }
    }

    private func render(
        panel: OverlayPanel,
        displayID: CGDirectDisplayID,
        tools: [any Tool],
        center: CGPoint,
        pointer: CGPoint,
        screen: NSScreen,
        visible: Bool,
        highlighted: Int?,
        running: Int?,
        chosen: Int?,
        marquee: CGRect?
    ) {
        let view = RingView(
            tools: tools,
            highlightedIndex: highlighted,
            runningIndex: running,
            chosenIndex: chosen,
            visible: visible,
            center: center,
            pointer: pointer,
            screenSize: screen.frame.size,
            marquee: marquee
        )
        if let hostingView = hosting[displayID] {
            hostingView.rootView = view
            panel.contentView = hostingView
        } else {
            let hostingView = NSHostingView(rootView: view)
            hosting[displayID] = hostingView
            panel.contentView = hostingView
        }
    }

    private func convertMarquee(_ rect: CGRect, screen: NSScreen) -> CGRect {
        CGRect(
            x: rect.minX - screen.frame.minX,
            y: screen.frame.maxY - rect.maxY,
            width: rect.width,
            height: rect.height
        )
    }
}

private extension NSScreen {
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }
}

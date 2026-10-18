import AppKit
import SwiftUI

final class PreviewOverlay {
    private var panel: OverlayPanel?
    private var hosting: NSHostingView<PreviewView>?

    func show(text: String, at cursor: CGPoint, on screen: NSScreen) {
        let panel = panel ?? OverlayPanelFactory.make()
        self.panel = panel
        let size = CGSize(width: 320, height: 180)
        let origin = PreviewLayout.position(cursor: cursor, size: size, screen: screen)
        let view = PreviewView(text: text)
        if let hosting {
            hosting.rootView = view
            panel.contentView = hosting
        } else {
            let hostingView = NSHostingView(rootView: view)
            hosting = hostingView
            panel.contentView = hostingView
        }
        panel.setFrame(CGRect(origin: origin, size: size), display: true)
        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }
}

struct PreviewView: View {
    let text: String

    var body: some View {
        ScrollView {
            Text(text)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(DesignTokens.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
        }
        .background(DesignTokens.surfaceRaised)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(DesignTokens.line, lineWidth: 1)
        )
    }
}

enum PreviewLayout {
    static func position(cursor: CGPoint, size: CGSize, screen: NSScreen) -> CGPoint {
        let visible = screen.visibleFrame
        var x = cursor.x + 22
        var y = cursor.y - 6 - size.height
        if x + size.width > visible.maxX { x = cursor.x - 22 - size.width }
        if y < visible.minY { y = cursor.y + 6 }
        return CGPoint(x: x, y: y)
    }
}

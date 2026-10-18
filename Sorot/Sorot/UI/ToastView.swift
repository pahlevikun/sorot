import AppKit
import SwiftUI

final class ToastOverlay {
    private var panel: OverlayPanel?
    private var hosting: NSHostingView<ToastView>?

    func show(_ text: String, hint: String?, duration: TimeInterval) {
        guard let screen = NSScreen.main else { return }
        let panel = panel ?? OverlayPanelFactory.make()
        self.panel = panel
        let view = ToastView(title: text, hint: hint)
        if let hosting {
            hosting.rootView = view
            panel.contentView = hosting
        } else {
            let hostingView = NSHostingView(rootView: view)
            hosting = hostingView
            panel.contentView = hostingView
        }
        let size = CGSize(width: 280, height: 64)
        let origin = CGPoint(
            x: screen.visibleFrame.midX - size.width / 2,
            y: screen.visibleFrame.maxY - size.height - 24
        )
        panel.setFrame(CGRect(origin: origin, size: size), display: true)
        panel.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.hide()
        }
    }

    func hide() {
        panel?.orderOut(nil)
    }
}

struct ToastView: View {
    let title: String
    let hint: String?

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(DesignTokens.text)
            if let hint {
                Text(hint)
                    .font(.system(size: 11))
                    .foregroundStyle(DesignTokens.textDim)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(DesignTokens.surfaceRaised)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(DesignTokens.line, lineWidth: 1))
    }
}

import SwiftUI

struct MarqueeView: View {
    let rect: CGRect
    let screenSize: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .stroke(DesignTokens.accent, lineWidth: 1.5)
                .background(Color.clear)
                .frame(width: rect.width, height: rect.height)
                .overlay(alignment: .topLeading) { cornerDots }
                .overlay(alignment: .bottomTrailing) {
                    Text(
                        String(
                            format: String(localized: "ui.marquee.size"),
                            Int(rect.width),
                            Int(rect.height)
                        )
                    )
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(DesignTokens.textMuted)
                        .padding(4)
                }
                .position(x: rect.midX, y: rect.midY)
        }
        .frame(width: screenSize.width, height: screenSize.height)
    }

    private var cornerDots: some View {
        ZStack {
            ForEach(0 ..< 4, id: \.self) { index in
                Circle()
                    .fill(DesignTokens.accent)
                    .frame(width: 9, height: 9)
                    .offset(cornerOffset(index))
            }
        }
    }

    private func cornerOffset(_ index: Int) -> CGSize {
        let halfW = rect.width / 2
        let halfH = rect.height / 2
        switch index {
        case 0: return CGSize(width: -halfW, height: -halfH)
        case 1: return CGSize(width: halfW, height: -halfH)
        case 2: return CGSize(width: -halfW, height: halfH)
        default: return CGSize(width: halfW, height: halfH)
        }
    }
}

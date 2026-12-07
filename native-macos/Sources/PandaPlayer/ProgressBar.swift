import SwiftUI
import AppKit
import PlayerCore

/// 进度条悬停状态。单独做成观察对象，避免鼠标移动时重绘整个播放界面。
final class SeekHover: ObservableObject {
    @Published var x: CGFloat?
}

/// 用 NSTrackingArea 捕捉鼠标在进度条上的横坐标（放在 Slider 底层，不拦拖动）。
private struct HoverReporter: NSViewRepresentable {
    let onChange: (CGFloat?) -> Void

    func makeNSView(context: Context) -> TrackingView {
        let view = TrackingView()
        view.onChange = onChange
        return view
    }

    func updateNSView(_ nsView: TrackingView, context: Context) {
        nsView.onChange = onChange
    }

    final class TrackingView: NSView {
        var onChange: ((CGFloat?) -> Void)?
        private var tracking: NSTrackingArea?

        override func updateTrackingAreas() {
            if let tracking { removeTrackingArea(tracking) }
            let area = NSTrackingArea(rect: .zero, options: [.activeInKeyWindow, .mouseMoved, .mouseEnteredAndExited, .inVisibleRect], owner: self)
            addTrackingArea(area)
            tracking = area
            super.updateTrackingAreas()
        }

        override func mouseEntered(with event: NSEvent) { report(event) }
        override func mouseMoved(with event: NSEvent) { report(event) }
        override func mouseExited(with event: NSEvent) { onChange?(nil) }

        private func report(_ event: NSEvent) {
            onChange?(convert(event.locationInWindow, from: nil).x)
        }
    }
}

/// 进度条：拖动即可跳转；鼠标悬停或拖动时，在指针上方显示该处对应的时间。
struct ProgressBar: View {
    @ObservedObject var store: PlayerStore
    @ObservedObject var hover: SeekHover

    var body: some View {
        Slider(value: $store.position, in: 0...max(store.duration, 1), onEditingChanged: { editing in
            store.isScrubbing = editing
            if !editing { store.seek(store.position) }
        })
        .controlSize(.mini)
        .disabled(store.current == nil)
        .background(HoverReporter { hover.x = $0 })
        // 与上面的 tracking area 互为兜底，任一路径拿到指针位置即可
        .onContinuousHover(coordinateSpace: .local) { phase in
            switch phase {
            case .active(let point): hover.x = point.x
            case .ended: hover.x = nil
            }
        }
        .overlay(alignment: .topLeading) { timeBubble }
        .accessibilityLabel("播放进度")
    }

    /// Slider 轨道两端有滑块半径的内缩，换算时间时要扣掉
    private var trackInset: CGFloat { 6 }

    @ViewBuilder
    private var timeBubble: some View {
        GeometryReader { geo in
            if let x = hover.x, store.duration > 0 {
                let usable = max(geo.size.width - trackInset * 2, 1)
                let pointer = min(max(x, trackInset), trackInset + usable)
                let fraction = (pointer - trackInset) / usable
                let label = PlaybackTime.label(fraction * store.duration)
                Text(label)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .frame(width: 62)
                    .padding(.vertical, 3)
                    .background(Color.black.opacity(0.85), in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 1))
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 2)
                    .position(x: min(max(pointer, 31), max(geo.size.width - 31, 31)), y: -9)
            }
        }
        .allowsHitTesting(false)
    }
}

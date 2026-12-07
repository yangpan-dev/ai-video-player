import SwiftUI

/// 底栏倍速按钮：按钮显示当前速度，点开是 3×2 的速率网格，当前项高亮。
/// 与 Vue 版底栏的倍速控件保持一致；选择后立即写入 mpv 并给出提示。
struct SpeedControl: View {
    @ObservedObject var store: PlayerStore

    private static let rates: [Double] = [0.5, 0.75, 1, 1.25, 1.5, 2]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)

    var body: some View {
        Button {
            store.brightnessVisible = false
            store.speedVisible.toggle()
        } label: {
            HStack(spacing: 3) {
                Text("\(store.speed.formatted())×")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                Image(systemName: "chevron.up")
                    .font(.system(size: 7, weight: .semibold))
                    .foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .foregroundStyle(.white.opacity(0.9))
            .background(Color.white.opacity(store.speedVisible ? 0.14 : 0.06), in: RoundedRectangle(cornerRadius: 6))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("播放速度")
        .accessibilityLabel("播放速度")
        .accessibilityIdentifier("speed-control")
        .popover(isPresented: $store.speedVisible, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 8) {
                Text("播放速度")
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.muted)
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(Self.rates, id: \.self) { rate in
                        Button { select(rate) } label: {
                            Text("\(rate.formatted())×")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .foregroundStyle(rate == store.speed ? Color.white : Color(red: 0.82, green: 0.84, blue: 0.88))
                                .background(rate == store.speed ? Palette.accent : SpeedControl.itemBackground, in: RoundedRectangle(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(rate == store.speed ? Palette.accent : Palette.border))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(rate.formatted()) 倍速")
                        .accessibilityAddTraits(rate == store.speed ? [.isSelected] : [])
                    }
                }
            }
            .padding(12)
            .frame(width: 196)
            // 弹出面板是独立窗口，不一定继承主窗口的深色外观，这里固定深色底与配色。
            .background(Palette.panel)
            .environment(\.colorScheme, .dark)
        }
    }

    /// 弹出面板里的未选中底色，固定深色以免跟随系统浅色外观变白。
    private static let itemBackground = Color(red: 31/255, green: 35/255, blue: 48/255)

    private func select(_ rate: Double) {
        store.speed = rate
        store.speedVisible = false
        store.showNotice("播放速度 \(rate.formatted())×")
    }
}

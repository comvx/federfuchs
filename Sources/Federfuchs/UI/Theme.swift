import SwiftUI

private extension NSColor {
    convenience init(rgb: Int) {
        self.init(srgbRed: Double(rgb >> 16) / 255, green: Double(rgb >> 8 & 255) / 255,
                  blue: Double(rgb & 255) / 255, alpha: 1)
    }
}

enum Ink {
    private static func pair(_ day: Int, _ night: Int) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            NSColor(rgb: appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? night : day)
        })
    }
    static let paper = pair(0xfff8e9, 0x2b2626)
    static let bar = pair(0xf5e8d0, 0x39302d)
    static let text = pair(0x412c25, 0xffeed8)
    static let dim = pair(0x795e4d, 0xd6beab)
    static let line = pair(0xdec8a7, 0x615047)
    static let green = pair(0x23634e, 0x9ad8b6)
    static let faint = pair(0xd9e8ce, 0x294639)
    static let action = pair(0x307154, 0xa4dcb4)
    static let onAction = pair(0xfffbea, 0x113629)
    static let rust = pair(0xa74524, 0xffb286)
    static let title = Font.system(size: 22, weight: .bold, design: .serif)
    static let heading = Font.system(size: 16, weight: .bold, design: .rounded)
    static let small = Font.system(size: 12, weight: .medium, design: .rounded)
    static let body = Font.system(size: 14, weight: .semibold, design: .rounded)
    static let radius: CGFloat = 8
    static let miniSize = CGSize(width: 320, height: 252)
    static let panelSize = CGSize(width: 440, height: 528)
}

struct SoftButton: ButtonStyle {
    var primary = false
    var quiet = false
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        Surface(configuration: configuration, primary: primary, quiet: quiet, enabled: enabled)
    }
    private struct Surface: View {
        let configuration: ButtonStyleConfiguration
        let primary, quiet, enabled: Bool
        @State private var hovered = false
        var body: some View {
            configuration.label
                .font(quiet ? Ink.body : .system(size: 13, weight: .bold, design: .rounded))
                .padding(.horizontal, quiet ? 4 : 12).frame(minHeight: 28)
                .foregroundStyle(primary && enabled ? Ink.onAction : quiet ? Ink.text : Ink.green)
                .background(primary && enabled ? Ink.action : quiet ? Color.clear : Ink.faint)
                .overlay(Ink.text.opacity(enabled ? (configuration.isPressed ? 0.17 : hovered ? 0.08 : 0) : 0))
                .clipShape(RoundedRectangle(cornerRadius: Ink.radius))
                .contentShape(Rectangle())
                .opacity(enabled ? 1 : 0.66)
                .onHover { hovered = $0 }
        }
    }
}

struct Money: View {
    let value: Int
    var body: some View {
        HStack(spacing: 4) {
            PixelBadge(heart: false)
            Text(value.formatted()).monospacedDigit().fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) Münzen")
    }
}

struct PixelBadge: View {
    let heart: Bool
    var body: some View {
        Canvas { ctx, _ in
            let rows = heart
            ? [".##...##.","#pp#.#rr#","#ppr#rrr#","#rrrrrrr#",".#rrrrd#.","..#rrd#..","...#d#...","....#...."]
            : ["...###...","..#yyy#..",".#ywwyy#.","#ywyyogy#","#yygyogy#","#ygyyogy#",".#yggy#..","..#ggg#..","...###..."]
            let colors: [Character: Int] = ["#":0x6b3823, "p":0xffb692, "r":0xed6141, "d":0xbd3d30,
                                             "y":0xffd343, "w":0xfff99b, "o":0xe58223, "g":0xf1a42c]
            for (y, row) in rows.enumerated() {
                for (x, c) in row.enumerated() {
                    guard let hex = colors[c] else { continue }
                    let rect = CGRect(x: x * 2, y: y * 2 + (heart ? 2 : 1), width: 2, height: 2)
                    ctx.fill(Path(rect), with: .color(Color(nsColor: NSColor(rgb: hex))))
                }
            }
        }.frame(width: 18, height: 20).accessibilityHidden(true)
    }
}

struct Rule: View {
    var body: some View { Rectangle().fill(Ink.line).frame(height: 1) }
}

struct Gauge: View {
    let fraction: Double
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Ink.bar
                Ink.action.frame(width: proxy.size.width * min(1, max(0, fraction)))
                HStack(spacing: 0) {
                    ForEach(0..<19, id: \.self) { _ in
                        Spacer()
                        Ink.paper.frame(width: 2)
                    }
                    Spacer()
                }
            }
        }
        .frame(height: 12)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Ink.text.opacity(0.14)))
        .accessibilityLabel("Fortschritt")
        .accessibilityValue(fraction.formatted(.percent))
    }
}

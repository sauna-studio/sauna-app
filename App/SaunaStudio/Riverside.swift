import SwiftUI

struct Riverside: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.studioTheme) private var theme

    var body: some View {
        let dusk = scheme == .dark
        Canvas { context, size in
            context.scaleBy(x: size.width / 400, y: size.height / 192)
            let sky = Color(rgb: dusk ? 0x414955 : 0xEBC898)
            let light = Color(rgb: dusk ? 0xFFC77A : 0xFAE2BA)
            let hills = Color(rgb: dusk ? 0x303D43 : 0x998D68)
            let woods = Color(rgb: dusk ? 0x1B3032 : 0x425952)
            let foreground = Color(rgb: dusk ? 0x0F1E21 : 0x233938)
            let water = Color(rgb: dusk ? 0x345157 : 0x839E91)
            func fill(_ color: Color, _ points: [CGPoint]) {
                var path = Path()
                path.addLines(points)
                path.closeSubpath()
                context.fill(path, with: .color(color))
            }
            func box(_ color: Color, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
                context.fill(Path(CGRect(x: x, y: y, width: w, height: h)), with: .color(color))
            }
            func pine(_ color: Color, _ x: CGFloat, _ y: CGFloat, _ height: CGFloat) {
                box(color, x - 1, y - height, 2, height)
                for tier in 0...3 {
                    let half = height * (0.08 + 0.033 * CGFloat(tier))
                    let tip = y - height + CGFloat(tier) * height * 0.18
                    let base = tip + height * 0.39
                    fill(color, [CGPoint(x: x, y: tip), CGPoint(x: x - half, y: base), CGPoint(x: x + half, y: base)])
                }
            }

            box(sky, 0, 0, 400, 192)
            context.fill(Path(ellipseIn: CGRect(x: 244, y: 26, width: 61, height: 61)), with: .color(theme.accent))
            for (x, y, width) in [(50, 35, 49), (74, 30, 37), (302, 45, 53), (218, 58, 43), (260, 62, 24)] {
                box(light.opacity(0.68), CGFloat(x), CGFloat(y), CGFloat(width), 2)
            }
            fill(hills, [
                .init(x: 0, y: 45), .init(x: 55, y: 67), .init(x: 143, y: 29), .init(x: 226, y: 77),
                .init(x: 248, y: 83), .init(x: 342, y: 57), .init(x: 400, y: 26),
                .init(x: 400, y: 124), .init(x: 0, y: 124),
            ])
            fill(woods, [
                .init(x: 0, y: 26), .init(x: 89, y: 65), .init(x: 150, y: 79), .init(x: 242, y: 110),
                .init(x: 310, y: 90), .init(x: 400, y: 67), .init(x: 400, y: 130), .init(x: 0, y: 130),
            ])
            for i in 0..<42 {
                let x = CGFloat(i * 10)
                let y = 117 - abs(x - 238) * 0.31
                pine(woods, x, y, CGFloat(7 + i * 37 % 14))
            }
            box(water, 0, 114, 400, 80)
            for row in 0..<17 {
                let x = CGFloat(262 + (row * 31) % 41 - row * 2)
                let y = CGFloat(115 + row * 4)
                box(light, x, y, CGFloat((row * 19) % 40 + 9), 1.5)
                box(woods, CGFloat((row * 67) % 350), y + 1, CGFloat(16 + row * 13 % 35), 1)
            }
            fill(foreground, [.init(x: 0, y: 96), .init(x: 182, y: 109), .init(x: 237, y: 129),
                              .init(x: 65, y: 142), .init(x: 0, y: 172)])
            for (x, h) in [(15, 115), (41, 95), (60, 69), (86, 71), (165, 45), (189, 58)] {
                pine(foreground, CGFloat(x), 117, CGFloat(h))
            }

            box(foreground, 143, 54, 7, 25)
            box(Color(rgb: 0xA4522F), 82, 81, 81, 31)
            fill(Color(rgb: 0xE39A56), [.init(x: 82, y: 82), .init(x: 106, y: 59), .init(x: 131, y: 82),
                                        .init(x: 131, y: 112), .init(x: 82, y: 112)])
            fill(foreground, [.init(x: 75, y: 83), .init(x: 104, y: 55), .init(x: 144, y: 55),
                              .init(x: 171, y: 83), .init(x: 128, y: 83), .init(x: 105, y: 63), .init(x: 84, y: 83)])
            box(foreground, 98, 84, 14, 28)
            box(light, 101, 87, 8, 12)
            box(light, 137, 87, 20, 13)
            box(foreground, 146, 87, 2, 13)
            box(light, 133, 46, 14, 2)
            box(light, 125, 41, 13, 2)
            fill(foreground, [.init(x: 400, y: 101), .init(x: 334, y: 126), .init(x: 400, y: 137)])
            for (x, h) in [(357, 44), (378, 78), (396, 105)] {
                pine(foreground, CGFloat(x), 121, CGFloat(h))
            }
            fill(foreground, [.init(x: 0, y: 154), .init(x: 130, y: 175), .init(x: 190, y: 192), .init(x: 0, y: 192)])
            fill(foreground, [.init(x: 300, y: 192), .init(x: 365, y: 165), .init(x: 400, y: 158), .init(x: 400, y: 192)])
        }
        .aspectRatio(400.0 / 192, contentMode: .fit)
        .clipShape(.rect(cornerRadius: 18))
        .accessibilityHidden(true)
    }
}

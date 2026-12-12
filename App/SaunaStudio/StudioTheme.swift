import SwiftUI

struct StudioTheme {
    let canvas: Color
    let panel: Color
    let accent: Color
    let ink: Color
    let secondary: Color
    let action: Color

    init(scheme: ColorScheme) {
        let dark = scheme == .dark
        canvas = Color(rgb: dark ? 0x292E33 : 0xE6E2DA)
        panel = Color(rgb: dark ? 0x1F2226 : 0xE0DACE)
        accent = Color(rgb: dark ? 0xFF6619 : 0xCC4400)
        ink = Color(rgb: dark ? 0xFAF4EA : 0x272C2A)
        secondary = Color(rgb: dark ? 0xC5C6C4 : 0x535750)
        // The original orange on linen is too low contrast for small text.
        action = Color(rgb: dark ? 0xFF955C : 0x953205)
    }
}

extension Color {
    init(rgb: UInt32) {
        self.init(
            .sRGB,
            red: Double((rgb >> 16) & 255) / 255,
            green: Double((rgb >> 8) & 255) / 255,
            blue: Double(rgb & 255) / 255
        )
    }
}

extension EnvironmentValues {
    @Entry var studioTheme = StudioTheme(scheme: .light)
}

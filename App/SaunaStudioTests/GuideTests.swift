import Foundation
import SwiftUI
import Testing
import UIKit
@testable import SaunaStudio

@Test func billingUnitsDescribeTheFourPlans() {
    #expect(VisitGuide.privateSauna.unit == "1枠ごと")
    #expect(VisitGuide.sharedSauna.unit == "人数 × 枠数")
    #expect(VisitGuide.dayTent.unit == "テントの張数 × 日数")
    #expect(VisitGuide.overnightTent.unit == "テントの張数 × 泊数")
    #expect(VisitGuide.combinedVisit.explanation.contains("チェックアウト日まで"))
}

@Test(arguments: [ColorScheme.light, .dark])
func guideTextRemainsReadable(scheme: ColorScheme) {
    let theme = StudioTheme(scheme: scheme)
    let environment = EnvironmentValues()
    func luminance(_ color: Color) -> Float {
        let rgb = color.resolve(in: environment)
        return 0.2126 * rgb.linearRed + 0.7152 * rgb.linearGreen + 0.0722 * rgb.linearBlue
    }
    for background in [theme.canvas, theme.panel] {
        for text in [theme.ink, theme.secondary, theme.action] {
            let a = luminance(text)
            let b = luminance(background)
            #expect((max(a, b) + 0.05) / (min(a, b) + 0.05) >= 4.5)
        }
    }
}

@Test(arguments: VisitGuide.allCases)
@MainActor func guideSymbolsExist(guide: VisitGuide) {
    #expect(UIImage(systemName: guide.symbol) != nil)
}

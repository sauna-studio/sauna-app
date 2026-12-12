import SwiftUI

@main
struct SaunaStudioApp: App {
    var body: some Scene {
        WindowGroup {
            StudioGuide()
        }
    }
}

struct StudioGuide: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.horizontalSizeClass) private var width
    @Environment(\.verticalSizeClass) private var height
    @State private var selection: VisitGuide?

    var body: some View {
        let theme = StudioTheme(scheme: scheme)
        NavigationSplitView {
            GuideIndex(selection: $selection, showsLandscape: width == .compact && height != .compact)
                .navigationSplitViewColumnWidth(min: 292, ideal: 354, max: 420)
        } detail: {
            let guide = selection ?? .combinedVisit
            GuidePage(guide: guide)
                // A new article should not inherit the previous article’s scroll position.
                .id(guide)
        }
        .navigationSplitViewStyle(.balanced)
        .environment(\.studioTheme, theme)
        .tint(theme.action)
    }
}

private struct GuideIndex: View {
    @Environment(\.studioTheme) private var theme
    @Binding var selection: VisitGuide?
    let showsLandscape: Bool

    var body: some View {
        List(selection: $selection) {
            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 10) {
                    Image(systemName: "water.waves")
                        .foregroundStyle(theme.accent)
                        .accessibilityHidden(true)
                    Text("Sauna Studio")
                }
                .font(.system(.title, design: .serif, weight: .semibold))
                if showsLandscape {
                    Riverside()
                }
                Text("ご利用ガイド")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
            }
            .foregroundStyle(theme.ink)
            .listRowInsets(.init(top: 16, leading: 22, bottom: 12, trailing: 22))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            ForEach(VisitGuide.allCases) { guide in
                NavigationLink(value: guide) {
                    GuideRow(guide: guide)
                }
                .accessibilityIdentifier("guide." + guide.rawValue)
                .listRowInsets(.init(top: 16, leading: 22, bottom: 16, trailing: 22))
                .listRowBackground(guide == selection ? theme.panel : Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(theme.canvas)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct GuideRow: View {
    @Environment(\.studioTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let guide: VisitGuide

    var body: some View {
        HStack(spacing: 16) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: guide.symbol)
                    .font(.title2)
                    .foregroundStyle(theme.action)
                    .frame(width: 32)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(guide.title)
                    .font(.headline)
                    .foregroundStyle(theme.ink)
                Text(guide.unit)
                    .font(.subheadline)
                    .foregroundStyle(theme.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct GuidePage: View {
    @Environment(\.studioTheme) private var theme
    @Environment(\.verticalSizeClass) private var height
    let guide: VisitGuide

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if height != .compact {
                    Riverside()
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(guide.title)
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(guide.unit)
                        .font(.headline)
                        .foregroundStyle(theme.action)
                }
                Text(guide.explanation)
                    .accessibilityIdentifier("detail." + guide.rawValue)
                Divider()
                VStack(alignment: .leading, spacing: 10) {
                    Label("ご利用例", systemImage: guide.symbol)
                        .font(.headline)
                        .foregroundStyle(theme.action)
                        .accessibilityAddTraits(.isHeader)
                    Text(guide.example)
                }
            }
            .lineSpacing(4)
            .foregroundStyle(theme.ink)
            .frame(maxWidth: 650, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(theme.canvas)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Vintage") {
    StudioGuide()
        .preferredColorScheme(.light)
}

#Preview("Pumpkin") {
    StudioGuide()
        .preferredColorScheme(.dark)
}

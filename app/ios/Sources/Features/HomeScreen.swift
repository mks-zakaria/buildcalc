import SwiftUI

struct HomeScreen: View {
    @Binding var path: [Route]
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.imperial.rawValue
    private var metric: Bool { units == UnitSystem.metric.rawValue }
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Catalog.all) { calc in
                    ToolCard(symbol: calc.symbol, title: L(calc.title(metric: metric)), subtitle: L(calc.subtitle(metric: metric))) {
                        path.append(.tool(calc.id, restore: nil))
                    }
                    .accessibilityIdentifier("tool.\(calc.id)")
                }
                // Feet-inch-fraction maths only matters in US units.
                if !metric {
                    ToolCard(symbol: "plus.forwardslash.minus", title: L("Feet & Inches"), subtitle: L("Fraction calculator")) {
                        path.append(.fraction(restore: nil))
                    }
                    .accessibilityIdentifier("tool.fraction")
                }
            }
            .padding(16)
        }
        .background(Theme.page)
        .navigationTitle("Build Calc")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { path.append(.history) } label: { Image(systemName: "clock.arrow.circlepath") }
                    .accessibilityLabel(L("History"))
                    .accessibilityIdentifier("home.history")
            }
            ToolbarItem(placement: .topBarLeading) {
                Button { path.append(.about) } label: { Image(systemName: "gearshape") }
                    .accessibilityLabel(L("Settings"))
                    .accessibilityIdentifier("home.about")
            }
        }
    }
}

private struct ToolCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(height: 30)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline).foregroundStyle(Theme.ink)
                    Text(subtitle).font(.footnote).foregroundStyle(Theme.dim)
                        .lineLimit(2, reservesSpace: true)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .card()
        }
        .buttonStyle(.plain)
    }
}

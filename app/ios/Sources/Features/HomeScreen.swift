import SwiftUI

/// Home: the last few calculations to pick up again, the feet-inch keypad one tap away, then the
/// calculators grouped by trade so the one you need is where you expect it.
struct HomeScreen: View {
    @Binding var path: [Route]
    @Environment(HistoryStore.self) private var history
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.imperial.rawValue
    private var metric: Bool { units == UnitSystem.metric.rawValue }
    @Environment(\.horizontalSizeClass) private var hSize
    /// Cards per row: two on iPhone, four on iPad.
    private var cols: Int { hSize == .regular ? 4 : 2 }

    /// Trade groups, in the order a job runs: ground, structure, roof and finish, then the tools.
    static let groups: [(title: String, ids: [String])] = [
        ("Concrete & Site", ["concrete", "gravel", "block", "rebar"]),
        ("Framing", ["framing", "rafters"]),
        ("Carpentry", ["stairs", Catalog.cutListID, "lumber"]),
        ("Roof & Interior", ["roofing", "drywall", "tile", "paint"]),
        ("Tools", ["convert"]),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.S.lg) {
                if !history.items.isEmpty { recent }

                // Feet-inch-fraction maths only matters in US units.
                if !metric {
                    Button { path.append(.fraction(restore: nil)) } label: { keypadBanner }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("tool.fraction")
                }

                ForEach(Self.groups, id: \.title) { group in
                    let calcs = group.ids.compactMap { HomeTool.find($0, metric: metric) }
                    VStack(alignment: .leading, spacing: Theme.S.sm) {
                        Text(L(group.title)).sectionHeader()
                        // A plain grid, not a lazy one: 13 cards, and cards stay put when you come back.
                        Grid(horizontalSpacing: Theme.S.md, verticalSpacing: Theme.S.md) {
                            ForEach(Array(stride(from: 0, to: calcs.count, by: cols)), id: \.self) { i in
                                GridRow {
                                    ForEach(calcs[i..<min(i + cols, calcs.count)]) { calc in
                                        ToolCard(symbol: calc.symbol, title: calc.title, subtitle: calc.subtitle) {
                                            path.append(calc.id == Catalog.cutListID ? .cutList(restore: nil) : .tool(calc.id, restore: nil))
                                        }
                                        .accessibilityIdentifier("tool.\(calc.id)")
                                    }
                                    // keep the last row's cards the same width as the rows above
                                    ForEach(0..<max(0, i + cols - calcs.count), id: \.self) { _ in
                                        Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(Theme.S.lg)
            .frame(maxWidth: 1180)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg)
        .navigationTitle("Truss")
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

    /// The last three saved calculations, each reopening with its inputs.
    private var recent: some View {
        VStack(alignment: .leading, spacing: Theme.S.sm) {
            Text(L("Recent")).sectionHeader()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.S.sm) {
                    ForEach(history.items.prefix(3)) { item in
                        Button {
                            if item.toolID == Catalog.fractionID {
                                path.append(.fraction(restore: item.inputs["expression"]))
                            } else if item.toolID == Catalog.cutListID {
                                path.append(.cutList(restore: item.inputs["state"]))
                            } else {
                                path.append(.tool(item.toolID, restore: item.inputs))
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.rows.first?.value ?? "—").font(Theme.F.number(18)).foregroundStyle(Theme.text).lineLimit(1)
                                Text(item.toolTitle).font(Theme.F.caption).foregroundStyle(Theme.textMuted).lineLimit(1)
                            }
                            .frame(minWidth: 120, alignment: .leading)
                            .padding(.horizontal, Theme.S.md).padding(.vertical, Theme.S.sm + 2)
                            .card()
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("home.recent")
                    }
                }
            }
        }
    }

    /// The feet-inch-fraction keypad, as a slab banner: it is the tool people open most.
    private var keypadBanner: some View {
        HStack(spacing: Theme.S.md) {
            Image(systemName: "plus.forwardslash.minus")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color(UIColor(hex: 0x1A0D04)))
                .frame(width: 48, height: 48)
                .background(Theme.slabAccent, in: RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(L("Feet & Inches")).font(Theme.F.headline).foregroundStyle(Theme.onSlab)
                Text(L("Fraction calculator")).font(Theme.F.label).foregroundStyle(Theme.onSlabMuted)
            }
            Spacer(minLength: Theme.S.sm)
            Image(systemName: "chevron.right").font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.onSlabMuted)
        }
        .padding(Theme.S.lg)
        .slabPanel()
    }
}

private struct ToolCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.S.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 40, height: 40)
                    .background(Theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.text)
                        .lineLimit(1).minimumScaleFactor(0.8)
                    Text(subtitle).font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                        .lineLimit(2, reservesSpace: true)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.S.md + 2)
            .card()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// A card on Home: one of the form calculators, or the cut list, which has its own screen.
private struct HomeTool: Identifiable {
    let id: String
    let symbol: String
    let title: String
    let subtitle: String

    static func find(_ id: String, metric: Bool) -> HomeTool? {
        if id == Catalog.cutListID {
            return HomeTool(id: id, symbol: "square.split.2x2", title: L("Cut List"), subtitle: L("Sheets and boards, least waste"))
        }
        guard let c = Catalog.find(id) else { return nil }
        return HomeTool(id: id, symbol: c.symbol, title: L(c.title(metric: metric)), subtitle: L(c.subtitle(metric: metric)))
    }
}

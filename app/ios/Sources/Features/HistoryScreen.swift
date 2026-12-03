import SwiftUI

struct HistoryScreen: View {
    @Binding var path: [Route]
    @Environment(HistoryStore.self) private var history
    @State private var confirmClear = false
    @State private var shown: ShownCard?

    private struct ShownCard: Identifiable {
        let id: UUID
        let image: UIImage
        let text: String
    }

    var body: some View {
        Group {
            if history.items.isEmpty {
                ContentUnavailableView(L("No saved calculations"),
                                       systemImage: "clock.arrow.circlepath",
                                       description: Text(L("Tap Save on any result and it shows up here.")))
            } else {
                List {
                    ForEach(history.items) { item in
                        HStack(spacing: 12) {
                            if let card = history.card(for: item) {
                                Button {
                                    shown = ShownCard(id: item.id, image: card, text: text(item))
                                } label: {
                                    Image(uiImage: card).resizable().scaledToFill()
                                        .frame(width: 54, height: 68, alignment: .top).clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.dim.opacity(0.25)))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(L("Result card"))
                                .accessibilityIdentifier("history.card")
                            }
                            Button { open(item) } label: { HistoryRow(item: item) }
                                .buttonStyle(.plain)
                        }
                    }
                    .onDelete { history.remove(at: $0) }
                }
                .readableWidth()
            }
        }
        .background(Theme.page)
        .navigationTitle(L("History"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !history.items.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("Clear All"), role: .destructive) { confirmClear = true }
                        .accessibilityIdentifier("history.clear")
                }
            }
        }
        .sheet(item: $shown) { card in
            NavigationStack {
                ScrollView {
                    Image(uiImage: card.image).resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
                        .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
                        .padding(20)
                        .accessibilityIdentifier("card.image")
                }
                .background(Theme.page)
                .navigationTitle(L("Result card"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button(L("Done")) { shown = nil } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { CardSharing.present(card: card.image, text: card.text) } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(L("Share"))
                        .accessibilityIdentifier("card.share")
                    }
                }
            }
        }
        .confirmationDialog(L("Delete every saved calculation?"), isPresented: $confirmClear, titleVisibility: .visible) {
            Button(L("Delete All"), role: .destructive) { history.clear() }
            Button(L("Cancel"), role: .cancel) {}
        }
    }

    private func text(_ item: SavedCalc) -> String {
        ([item.toolTitle, ""] + item.rows.map { "\($0.label): \($0.value)" }).joined(separator: "\n")
    }

    /// Every entry reopens where it was made, with what was typed.
    private func open(_ item: SavedCalc) {
        if item.toolID == Catalog.fractionID {
            path.append(.fraction(restore: item.inputs["expression"]))
        } else if item.toolID == Catalog.cutListID {
            path.append(.cutList(restore: item.inputs["state"]))
        } else if Catalog.find(item.toolID) != nil {
            path.append(.tool(item.toolID, restore: item.inputs))
        }
    }
}

private struct HistoryRow: View {
    let item: SavedCalc

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.toolTitle).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.accent)
                Spacer()
                Text(item.date, format: .dateTime.month(.abbreviated).day().hour().minute())
                    .font(.caption).foregroundStyle(Theme.dim)
            }
            if let first = item.rows.first {
                HStack(alignment: .firstTextBaseline) {
                    Text(first.label).foregroundStyle(Theme.dim).lineLimit(2)
                    Spacer(minLength: 8)
                    Text(first.value).font(.headline).monospacedDigit()
                }
            }
            if item.rows.count > 1 {
                Text(item.rows.dropFirst().prefix(3).map { "\($0.label) \($0.value)" }.joined(separator: "  ·  "))
                    .font(.caption).foregroundStyle(Theme.dim).lineLimit(1)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

struct AboutScreen: View {
    @AppStorage(FtIn.precisionKey) private var precision = 16
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.imperial.rawValue
    @AppStorage(Prefs.currencyKey) private var currency = "USD"
    @AppStorage(Prefs.languageKey) private var language = AppLanguage.system.rawValue
    @AppStorage(Prefs.themeKey) private var theme = AppTheme.system.rawValue

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        List {
            Section {
                Picker(L("Units"), selection: $units) {
                    Text(L("US (feet, inches)")).tag(UnitSystem.imperial.rawValue)
                    Text(L("Metric (m, cm)")).tag(UnitSystem.metric.rawValue)
                }
                .accessibilityIdentifier("settings.units")
                Picker(L("Currency"), selection: $currency) {
                    ForEach(Prefs.currencies, id: \.self) { Text(Prefs.currencyName($0)).tag($0) }
                }
                .accessibilityIdentifier("settings.currency")
                if units == UnitSystem.imperial.rawValue {
                    Picker(L("Round lengths to"), selection: $precision) {
                        ForEach(FtIn.precisions, id: \.self) { Text("1/\($0) in").tag($0) }
                    }
                    .accessibilityIdentifier("settings.precision")
                }
            } header: {
                Text(L("Measurements"))
            } footer: {
                Text(L("Saved calculations keep the units they were made in."))
            }
            Section(L("Display")) {
                Picker(L("Language"), selection: $language) {
                    ForEach(AppLanguage.allCases) { Text($0.nativeName).tag($0.rawValue) }
                }
                .accessibilityIdentifier("settings.language")
                Picker(L("Appearance"), selection: $theme) {
                    ForEach(AppTheme.allCases) { Text($0.label).tag($0.rawValue) }
                }
                .accessibilityIdentifier("settings.theme")
            }
            Section(L("Estimates")) {
                Text(L("Results are estimates for planning and ordering. Material sizes, coverage and building rules vary, so check the product label, your supplier and your local code before you buy or build."))
                    .font(.callout)
            }
            Section(L("Your data")) {
                Text(L("Saved calculations stay on this phone. The app has no account and sends none of your measurements anywhere. Ads are provided by Google AdMob."))
                    .font(.callout)
                if AdService.shared.privacyOptionsRequired {
                    Button(L("Ad privacy choices")) { AdService.shared.showPrivacyOptions() }
                        .accessibilityIdentifier("about.privacy")
                }
                Link(L("Privacy policy"), destination: URL(string: "https://truss-calc.vercel.app/privacy.html")!)
                    .accessibilityIdentifier("about.policy")
                Link(L("Support"), destination: URL(string: "https://truss-calc.vercel.app/support.html")!)
                    .accessibilityIdentifier("about.support")
            }
            Section {
                LabeledContent(L("Version"), value: version)
            }
        }
        .readableWidth()
        .navigationTitle(L("Settings"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

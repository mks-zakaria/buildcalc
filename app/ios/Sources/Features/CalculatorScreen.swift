import StoreKit
import SwiftUI

/// One screen for every material calculator: the form comes from `calc.fields`, the
/// results from `calc.compute`, recalculated on every keystroke.
struct CalculatorScreen: View {
    let calc: Calculator
    /// The units this form is in: the saved ones when reopening history, otherwise Settings.
    private let metric: Bool
    @Environment(HistoryStore.self) private var history
    @Environment(\.requestReview) private var requestReview
    @State private var raw: [String: String]
    @State private var saved = false
    @State private var showedResult = false
    @State private var sharing = false
    @State private var snapshotter = ModelSnapshotter()
    @FocusState private var focus: String?
    @Environment(\.horizontalSizeClass) private var hSize

    static let unitsKey = "_units"

    init(calc: Calculator, restore: [String: String]?) {
        self.calc = calc
        let metric = restore?[Self.unitsKey].map { $0 == UnitSystem.metric.rawValue } ?? Prefs.metric
        self.metric = metric
        _raw = State(initialValue: restore ?? calc.defaults(metric: metric))
    }

    private var values: Values { Values(raw: raw, metric: metric) }
    private var title: String { L(calc.title(metric: metric)) }
    private var rows: [ResultRow] { calc.compute(values) }
    private var model: [Part] { Model3D.parts(for: calc.id, values) }
    private var visibleFields: [Field] { calc.fields.filter { $0.showIf?(values) ?? true } }

    var body: some View {
        let rows = rows
        ScrollView {
            Group {
                if wide {
                    // iPad: what you type on the left, what you get on the right
                    HStack(alignment: .top, spacing: 20) {
                        VStack(spacing: 14) { fieldsCard; fractionRow; actions(rows); noteCard }
                            .frame(maxWidth: .infinity)
                        VStack(spacing: 14) { modelPanel; breakdown(rows) }
                            .frame(maxWidth: .infinity)
                    }
                    .frame(maxWidth: 1180)
                    .frame(maxWidth: .infinity)
                } else {
                    VStack(spacing: 14) { modelPanel; fieldsCard; breakdown(rows); actions(rows); noteCard }
                }
            }
            .padding(.horizontal, wide ? 24 : 16).padding(.bottom, 16).padding(.top, 6)
        }
        .scrollDismissesKeyboard(.interactively)
        // Pinned, not scrolled: the answer stays on screen while the keyboard covers the lower fields.
        .safeAreaInset(edge: .top, spacing: 0) {
            headline(rows)
                .frame(maxWidth: wide ? 1180 : .infinity)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, wide ? 24 : 16).padding(.top, 8).padding(.bottom, 8)
                .background(Theme.page)
        }
        .background(Theme.page)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Clear")) { raw = calc.defaults(metric: metric); saved = false }
                    .accessibilityIdentifier("calc.clear")
            }
            ToolbarItemGroup(placement: .keyboard) {
                // iPhone: fractions ride above the keyboard. iPad: the floating keyboard bar
                // swallows the first tap, so the chips sit under the form instead (fractionRow).
                if !wide, let f = inchesFocus {
                    ScrollView(.horizontal, showsIndicators: false) { fractionChips(f) }
                }
                Spacer()
                Button(L("Done")) { focus = nil }.fontWeight(.semibold)
            }
        }
        .onChange(of: raw) { _, _ in saved = false }
        .onChange(of: rows.isEmpty) { _, empty in if !empty { showedResult = true } }
        .onAppear { if !rows.isEmpty { showedResult = true } }
        .onDisappear { if showedResult { AdService.shared.calculationFinished() } }
    }

    // MARK: - pieces, arranged in one column on iPhone and two on iPad

    private var wide: Bool { hSize == .regular }
    private var modelHeight: CGFloat { wide ? 380 : 190 }

    @ViewBuilder private var modelPanel: some View {
        if !model.isEmpty {
            ModelView(parts: model, startYaw: Model3D.startYaw(for: calc.id), snapshotter: snapshotter)
                .frame(height: modelHeight)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: Theme.R.lg, style: .continuous))
                // the dimensions the model is drawn from, so the picture can be checked
                .overlay(alignment: .bottomLeading) {
                    let dims = dimensionText()
                    if !dims.isEmpty {
                        Text(dims)
                            .font(Theme.F.number(15)).foregroundStyle(Theme.onSlab)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.horizontal, Theme.S.md).padding(.vertical, 6)
                            .background(Color(UIColor(hex: 0x1F2731)).opacity(0.92), in: Capsule())
                            .padding(Theme.S.md)
                            .accessibilityIdentifier("calc.dims")
                    }
                }
        }
    }

    /// The inches field being edited, when fractions apply to it.
    private var inchesFocus: String? {
        guard !metric, let f = focus, f.hasSuffix(".in") || isInchesField(f) else { return nil }
        return f
    }

    private func fractionChips(_ f: String) -> some View {
        HStack(spacing: 6) {
            ForEach(["1/2", "1/4", "3/4", "1/8", "3/8", "5/8", "7/8", "1/16"], id: \.self) { frac in
                Button(frac) { setFraction(frac, on: f) }
                    .buttonStyle(.bordered).font(.callout)
                    .accessibilityIdentifier("frac.\(frac)")
            }
        }
    }

    /// iPad only: the fraction chips under the form while an inches field is being edited.
    @ViewBuilder private var fractionRow: some View {
        if let f = inchesFocus {
            fractionChips(f).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var fieldsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(visibleFields.enumerated()), id: \.element.id) { i, field in
                if i > 0 { Divider().padding(.leading, 14) }
                FieldRow(field: field, metric: metric, raw: $raw, focus: $focus)
            }
        }
        .card()
    }

    @ViewBuilder private func breakdown(_ rows: [ResultRow]) -> some View {
        if rows.count > 1 {
            Text(L("Breakdown")).sectionHeader().padding(.top, Theme.S.xs)
            VStack(spacing: 0) {
                ForEach(Array(rows.dropFirst().enumerated()), id: \.element.id) { i, r in
                    if i > 0 { Divider().padding(.leading, 14) }
                    HStack {
                        Text(r.label).font(Theme.F.body).foregroundStyle(Theme.textMuted)
                        Spacer()
                        Text(r.value).font(Theme.F.number(18))
                            .foregroundStyle(r.isCost == true ? Theme.accent : Theme.text)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .accessibilityElement(children: .combine)
                }
            }
            .card()
        }
    }

    @ViewBuilder private func actions(_ rows: [ResultRow]) -> some View {
        if !rows.isEmpty {
            HStack(spacing: 12) {
                Button {
                    var inputs = raw
                    inputs[Self.unitsKey] = metric ? UnitSystem.metric.rawValue : UnitSystem.imperial.rawValue
                    let item = SavedCalc(toolID: calc.id, toolTitle: title, date: Date(), inputs: inputs, rows: rows)
                    saved = true
                    Task {
                        history.add(item, card: await card(rows, date: item.date))
                        AdService.shared.requestTrackingIfNeeded()
                        if history.noteSaveAndCheckReview() {
                            try? await Task.sleep(for: .seconds(1.5))
                            requestReview()
                        }
                    }
                } label: {
                    Label(L(saved ? "Saved" : "Save"), systemImage: saved ? "checkmark" : "tray.and.arrow.down")
                        .frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .disabled(saved)
                .accessibilityIdentifier("calc.save")

                Button {
                    sharing = true
                    Task {
                        CardSharing.present(card: await card(rows, date: Date()), text: shareText(rows))
                        sharing = false
                    }
                } label: {
                    // drawing the card takes a moment on older phones: show that it's working
                    Group {
                        if sharing { ProgressView() } else { Label(L("Share"), systemImage: "square.and.arrow.up") }
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .disabled(sharing)
                .accessibilityIdentifier("calc.share")
            }
        }
    }

    private var noteCard: some View {
        // How the figures are worked out: open by default, so it is never hidden
        VStack(alignment: .leading, spacing: Theme.S.sm) {
            Label(L("How it's worked out"), systemImage: "function")
                .font(Theme.F.label).foregroundStyle(Theme.text)
            Text(L(calc.note(metric: metric)))
                .font(.system(size: 15)).foregroundStyle(Theme.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.S.lg)
        .card()
        .accessibilityElement(children: .combine)
    }

    /// The answer panel, pinned above the form: the main result in display type, then the
    /// figures people buy from (the next quantity and the cost), so nothing that matters is
    /// below the fold while typing.
    private func headline(_ rows: [ResultRow]) -> some View {
        let row = rows.first
        // While typing, the panel shrinks to the answer alone so it never covers the field
        // being edited; the figures come back when the keyboard closes.
        let compact = focus != nil
        return VStack(alignment: .leading, spacing: compact ? 2 : Theme.S.sm) {
            Text(row?.label ?? L(calc.subtitle(metric: metric)))
                .font(Theme.F.label).foregroundStyle(Theme.onSlabMuted)
            Text(row?.value ?? L("Enter dimensions"))
                .font(row == nil ? Theme.F.headline : (compact ? Theme.F.number(34) : Theme.F.display))
                .minimumScaleFactor(0.45).lineLimit(1)
                .foregroundStyle(row == nil ? Theme.onSlabMuted : Theme.onSlab)
                .contentTransition(.numericText())
                .animation(.snappy, value: row?.value)
                .accessibilityIdentifier("calc.primary")
            let keys = keyFigures(rows)
            if !keys.isEmpty && !compact {
                HStack(spacing: Theme.S.sm) {
                    ForEach(keys) { k in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(k.value).font(Theme.F.number(20))
                                .foregroundStyle(k.isCost == true ? Theme.slabAccent : Theme.onSlab)
                                .lineLimit(1).minimumScaleFactor(0.6)
                                .contentTransition(.numericText())
                            Text(k.label).font(Theme.F.caption).foregroundStyle(Theme.onSlabMuted).lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Theme.S.md).padding(.vertical, Theme.S.sm)
                        // solid, so the panel's grid never runs behind a number
                        .background(Color(UIColor(hex: 0x1F2731)), in: RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous))
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("calc.key")
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.S.lg).padding(.vertical, compact ? Theme.S.sm : Theme.S.lg)
        .slabPanel()
        .animation(.snappy(duration: 0.25), value: compact)
    }

    /// Up to two figures for the panel: what to buy (bags, sheets, studs…) and the cost when
    /// priced; otherwise the next figures in the breakdown.
    private func keyFigures(_ rows: [ResultRow]) -> [ResultRow] {
        let rest = Array(rows.dropFirst())
        var out: [ResultRow] = []
        if let b = rest.first(where: { $0.isBuy == true }) { out.append(b) }
        if let c = rest.first(where: { $0.isCost == true }) { out.append(c) }
        for r in rest where out.count < 2 && !out.contains(r) && r.isCost != true { out.append(r) }
        return out
    }

    /// "24' × 12' × 4\"" from the length fields as entered (metres in metric).
    private func dimensionText() -> String {
        filledInputs().filter { input in
            visibleFields.contains { f in
                guard L(f.label(metric: metric)) == input.label else { return false }
                switch f.kind { case .feetInches, .inches: return true; default: return false }
            }
        }
        .map(\.text).prefix(3).joined(separator: " × ")
    }

    private func isInchesField(_ key: String) -> Bool {
        calc.fields.contains { f in
            guard f.id == key, case .inches = f.kind else { return false }
            return true
        }
    }

    /// Keeps the whole inches already typed and swaps the fraction: "3" → "3 1/2", "3 1/4" → "3 1/2".
    private func setFraction(_ frac: String, on key: String) {
        let current = (raw[key] ?? "").trimmingCharacters(in: .whitespaces)
        let whole = current.split(separator: " ").first.map(String.init) ?? ""
        raw[key] = whole.isEmpty || whole.contains("/") ? frac : "\(whole) \(frac)"
    }

    /// The result as a picture: the model as it is turned right now, the answer, the
    /// breakdown and the cost.
    private func card(_ rows: [ResultRow], date: Date) async -> UIImage? {
        let picture = model.isEmpty ? nil : await snapshotter.image()
        let filled = filledInputs()
        return ResultCard(title: title, symbol: calc.symbol, date: date,
                          inputs: filled.filter { !$0.isPrice }.map { ($0.label, $0.text) },
                          rows: rows, priceNote: filled.first { $0.isPrice }?.text, model: picture).image()
    }

    private func shareText(_ rows: [ResultRow]) -> String {
        ([title] + filledInputs().map { "\($0.label): \($0.text)" } + [""] + rows.map { "\($0.label): \($0.value)" })
            .joined(separator: "\n")
    }

    /// Every filled-in field, in the form's units and the app's language.
    private func filledInputs() -> [(label: String, text: String, isPrice: Bool)] {
        var out: [(label: String, text: String, isPrice: Bool)] = []
        for f in visibleFields {
            let label = L(f.label(metric: metric))
            let typed = (raw[f.id] ?? "").trimmingCharacters(in: .whitespaces)
            switch f.kind {
            case .feetInches:
                guard let v = values.length(f.id) else { continue }
                out.append((label, metric ? Fmt.num(v * Metric.mPerIn, 3) + " m" : FtIn.format(inches: v), false))
            case .choice:
                let options = f.options(metric: metric)
                out.append((label, L(options[min(values.choice(f.id), options.count - 1)]), false))
            case .inches(let mm):
                guard !typed.isEmpty else { continue }
                out.append((label, typed + (metric ? (mm ? " mm" : " cm") : "\""), false))
            case .percent:
                guard !typed.isEmpty else { continue }
                out.append((label, typed + "%", false))
            case .money(let per, let metricPer):
                guard let price = values.num(f.id) else { continue }
                out.append((label, LF("%@ per %@", Fmt.money(price), L(metric ? (metricPer ?? per) : per)), true))
            case .number(let unit, let metricUnit):
                guard !typed.isEmpty else { continue }
                out.append((label, "\(typed) \(metric ? (metricUnit ?? unit) : unit)".trimmingCharacters(in: .whitespaces), false))
            case .count:
                guard !typed.isEmpty else { continue }
                out.append((label, typed, false))
            }
        }
        return out
    }
}

private struct FieldRow: View {
    let field: Field
    let metric: Bool
    @Binding var raw: [String: String]
    var focus: FocusState<String?>.Binding

    private var label: String { L(field.label(metric: metric)) }

    var body: some View {
        HStack(spacing: 10) {
            Text(label).font(Theme.F.body).foregroundStyle(Theme.text)
            Spacer(minLength: 8)
            switch field.kind {
            case .feetInches:
                if metric {
                    box(field.id, unit: "m", width: 96, pad: .decimalPad)
                } else {
                    box(field.id + ".ft", unit: "ft", width: 64, pad: .decimalPad)
                    box(field.id + ".in", unit: "in", width: 76, pad: .decimalPad)
                }
            case .inches(let mm):
                box(field.id, unit: metric ? (mm ? "mm" : "cm") : "in", width: 96, pad: .decimalPad)
            case .number(let unit, let metricUnit):
                box(field.id, unit: metric ? (metricUnit ?? unit) : unit, width: 84, pad: .decimalPad)
            case .count:
                box(field.id, unit: nil, width: 84, pad: .numberPad)
            case .percent:
                box(field.id, unit: "%", width: 84, pad: .decimalPad)
            case .money(let per, let metricPer):
                Text(Fmt.currencySymbol()).foregroundStyle(Theme.dim)
                box(field.id, unit: "/ " + L(metric ? (metricPer ?? per) : per), width: 84, pad: .decimalPad)
            case .choice:
                let options = field.options(metric: metric)
                Picker(label, selection: Binding(
                    get: { min(Int(raw[field.id] ?? "") ?? 0, options.count - 1) },
                    set: { raw[field.id] = String($0) })) {
                    ForEach(Array(options.enumerated()), id: \.offset) { i, name in Text(L(name)).tag(i) }
                }
                .labelsHidden()
                .accessibilityIdentifier("field.\(field.id)")
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 60)
    }

    private func box(_ key: String, unit: String?, width: CGFloat, pad: UIKeyboardType) -> some View {
        HStack(spacing: 5) {
            TextField("0", text: Binding(get: { raw[key] ?? "" }, set: { raw[key] = $0 }))
                .keyboardType(pad)
                .multilineTextAlignment(.trailing)
                .font(Theme.F.number(19))
                .focused(focus, equals: key)
                .padding(.horizontal, 10)
                .frame(width: width, height: Theme.fieldHeight)
                .background(Theme.field, in: RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous))
                // the box being typed in is unmistakable, even in sunlight
                .overlay(RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous)
                    .stroke(focus.wrappedValue == key ? Theme.accent : .clear, lineWidth: 2))
                .accessibilityIdentifier("field.\(key)")
                .accessibilityLabel(unit.map { "\(label), \($0)" } ?? label)
            if let unit, !unit.isEmpty { Text(unit).font(Theme.F.label).foregroundStyle(Theme.textMuted).fixedSize() }
        }
    }
}

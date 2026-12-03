import StoreKit
import SwiftUI

/// What the cut-list screen holds, saved as JSON in history so a list reopens as typed.
struct CutListState: Codable, Equatable {
    var boards = false            // false: sheets (plywood, MDF); true: boards (lengths only)
    var stockL = ""
    var stockW = ""
    var kerf = ""
    var price = ""
    var canRotate = true
    var parts: [CutList.Part] = []

    static func fresh(metric: Bool) -> CutListState {
        CutListState(stockL: metric ? "2440" : "96", stockW: metric ? "1220" : "48",
                     kerf: metric ? "3" : "1/8", parts: [CutList.Part(name: "A", length: "", width: "", qty: "1")])
    }

    var json: String { (try? JSONEncoder().encode(self)).flatMap { String(data: $0, encoding: .utf8) } ?? "" }
    static func decode(_ s: String?) -> CutListState? {
        s.flatMap { $0.data(using: .utf8) }.flatMap { try? JSONDecoder().decode(CutListState.self, from: $0) }
    }

    /// Typed text to inches: inches with fractions in US units, millimetres in metric.
    static func inches(_ text: String, metric: Bool) -> Double? {
        guard let x = MixedNumber.parse(text), x > 0 else { return nil }
        return metric ? x / 25.4 : x
    }

    /// The plan for what is typed; nil until the stock and at least one part are filled.
    func plan(metric: Bool) -> CutList.Plan? {
        guard let l = Self.inches(stockL, metric: metric) else { return nil }
        let k = MixedNumber.parse(kerf).map { metric ? $0 / 25.4 : $0 } ?? 0
        let needs: [CutList.Need] = parts.compactMap { p in
            guard let len = Self.inches(p.length, metric: metric) else { return nil }
            let qty = max(1, Int(p.qty) ?? 1)
            let name = p.name.trimmingCharacters(in: .whitespaces).isEmpty ? "?" : p.name
            if boards { return CutList.Need(name: name, length: len, width: 0, qty: qty) }
            guard let w = Self.inches(p.width, metric: metric) else { return nil }
            return CutList.Need(name: name, length: len, width: w, qty: qty)
        }
        guard !needs.isEmpty else { return nil }
        if boards {
            return CutList.boards(needs, stockL: l, boardWidth: metric ? 90 / 25.4 : 3.5, kerf: k)
        }
        guard let w = Self.inches(stockW, metric: metric) else { return nil }
        return CutList.sheets(needs, stockL: l, stockW: w, kerf: k, canRotate: canRotate)
    }
}

/// Cut-list optimiser: stock size, saw kerf and the parts; out come the sheets or boards to buy
/// and a drawing of every cut.
struct CutListScreen: View {
    @Environment(HistoryStore.self) private var history
    @Environment(\.requestReview) private var requestReview
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.imperial.rawValue
    private var metric: Bool { units == UnitSystem.metric.rawValue }
    @State private var state: CutListState
    @State private var saved = false
    @State private var sharing = false
    @FocusState private var focus: String?

    init(restore: String? = nil) {
        _state = State(initialValue: CutListState.decode(restore) ?? CutListState.fresh(metric: Prefs.metric))
    }

    private var plan: CutList.Plan? { state.plan(metric: metric) }
    private var unit: String { metric ? "mm" : "in" }

    var body: some View {
        let plan = self.plan
        let rows = Self.rows(plan, state: state, metric: metric)
        ScrollViewReader { proxy in
        ScrollView {
            Group {
                if wide {
                    // iPad: stock and parts on the left, the cutting plans on the right
                    HStack(alignment: .top, spacing: 20) {
                        VStack(alignment: .leading, spacing: Theme.S.lg) { modePicker; stockCard; partsCard; howItWorks }
                            .frame(maxWidth: .infinity)
                        VStack(alignment: .leading, spacing: Theme.S.lg) { results(plan, rows) }
                            .frame(maxWidth: .infinity)
                    }
                    .frame(maxWidth: 1180)
                    .frame(maxWidth: .infinity)
                } else {
                    VStack(alignment: .leading, spacing: Theme.S.lg) {
                        modePicker
                        stockCard
                        partsCard
                        results(plan, rows)
                        howItWorks
                    }
                }
            }
            .padding(.horizontal, wide ? 24 : 16).padding(.bottom, 16).padding(.top, 6)
        }
        #if DEBUG
        .task {   // screenshots of the cutting plans: `-screen cutlist -demo -scrollResults`
            guard ProcessInfo.processInfo.arguments.contains("-scrollResults") else { return }
            try? await Task.sleep(for: .milliseconds(400))
            proxy.scrollTo("results", anchor: .top)
        }
        #endif
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            headline(rows)
                .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 8)
                .background(Theme.page)
        }
        .background(Theme.page)
        .navigationTitle(L("Cut List"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Clear")) { state = CutListState.fresh(metric: metric); saved = false }
                    .accessibilityIdentifier("calc.clear")
            }
            ToolbarItemGroup(placement: .keyboard) {
                if !metric, let f = focus, !f.hasSuffix(".qty"), !f.hasSuffix(".price") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(["1/2", "1/4", "3/4", "1/8", "3/8", "5/8", "7/8", "1/16"], id: \.self) { frac in
                                Button(frac) { setFraction(frac, on: f) }.buttonStyle(.bordered).font(.callout)
                            }
                        }
                    }
                }
                Spacer()
                Button(L("Done")) { focus = nil }.fontWeight(.semibold)
            }
        }
        .onChange(of: state) { _, _ in saved = false }
        .onDisappear { if plan != nil { AdService.shared.calculationFinished() } }
    }

    // MARK: rows

    /// The headline (how many to buy) first, then waste, parts and cost.
    static func rows(_ plan: CutList.Plan?, state: CutListState, metric: Bool) -> [ResultRow] {
        guard let plan, plan.count > 0 else { return [] }
        let pieces = plan.stock.reduce(0) { $0 + $1.count }
        var rows = [
            ResultRow(label: state.boards ? L("Boards") : L("Panels"), value: Fmt.num(Double(plan.count), 0)),
            ResultRow(label: L("Waste"), value: Fmt.num(plan.wastePercent, 0) + "%"),
            ResultRow(label: L("Parts"), value: Fmt.num(Double(pieces), 0), isBuy: true),
        ]
        if let price = MixedNumber.parse(state.price), price > 0 {
            rows.append(ResultRow(label: L("Cost"), value: Fmt.money(price * Double(plan.count)), isCost: true))
        }
        return rows
    }

    private func headline(_ rows: [ResultRow]) -> some View {
        let compact = focus != nil
        return VStack(alignment: .leading, spacing: compact ? 2 : Theme.S.sm) {
            Text(rows.first.map { L("To buy") + " · " + $0.label } ?? L("Sheets and boards to buy"))
                .font(Theme.F.label).foregroundStyle(Theme.onSlabMuted)
            Text(rows.first?.value ?? L("Enter parts"))
                .font(rows.isEmpty ? Theme.F.headline : (compact ? Theme.F.number(34) : Theme.F.display))
                .minimumScaleFactor(0.45).lineLimit(1)
                .foregroundStyle(rows.isEmpty ? Theme.onSlabMuted : Theme.onSlab)
                .contentTransition(.numericText())
                .accessibilityIdentifier("calc.primary")
            if rows.count > 1 && !compact {
                HStack(spacing: Theme.S.sm) {
                    ForEach(rows.dropFirst()) { k in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(k.value).font(Theme.F.number(20))
                                .foregroundStyle(k.isCost == true ? Theme.slabAccent : Theme.onSlab)
                                .lineLimit(1).minimumScaleFactor(0.6)
                            Text(k.label).font(Theme.F.caption).foregroundStyle(Theme.onSlabMuted).lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Theme.S.md).padding(.vertical, Theme.S.sm)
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

    // MARK: form

    private var stockCard: some View {
        VStack(spacing: 0) {
            line(state.boards ? L("Board length") : L("Sheet length")) { box("stock.l", $state.stockL, unit: unit) }
            if !state.boards {
                Divider().padding(.leading, 14)
                line(L("Sheet width")) { box("stock.w", $state.stockW, unit: unit) }
            }
            Divider().padding(.leading, 14)
            line(L("Saw kerf")) { box("stock.kerf", $state.kerf, unit: unit) }
            Divider().padding(.leading, 14)
            line(L("Price")) {
                Text(Fmt.currencySymbol()).foregroundStyle(Theme.dim)
                box("stock.price", $state.price, unit: "/ " + (state.boards ? L("board") : L("sheet")))
            }
            if !state.boards {
                Divider().padding(.leading, 14)
                Toggle(L("Parts can turn"), isOn: $state.canRotate)
                    .font(Theme.F.body).tint(Theme.accent)
                    .padding(.horizontal, 14).frame(minHeight: 56)
                    .accessibilityIdentifier("cut.rotate")
            }
        }
        .card()
    }

    @Environment(\.horizontalSizeClass) private var hSize
    private var wide: Bool { hSize == .regular }

    private var modePicker: some View {
        Picker(L("Stock"), selection: $state.boards) {
            Text(L("Panels")).tag(false)
            Text(L("Boards")).tag(true)
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier("cut.mode")
    }

    @ViewBuilder private func results(_ plan: CutList.Plan?, _ rows: [ResultRow]) -> some View {
        if let plan {
            Color.clear.frame(height: 0).id("results")
            if !plan.tooBig.isEmpty {
                Label(String(format: L("Too big for the stock: %@"), Array(Set(plan.tooBig)).sorted().joined(separator: ", ")),
                      systemImage: "exclamationmark.triangle.fill")
                    .font(Theme.F.label).foregroundStyle(Theme.danger)
                    .accessibilityIdentifier("cut.tooBig")
            }
            ForEach(plan.stock.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: Theme.S.sm) {
                    Text("\(state.boards ? L("Board") : L("Sheet")) \(i + 1)").sectionHeader()
                    CutDiagram(plan: plan, index: i, boards: state.boards, metric: metric)
                        .accessibilityIdentifier("cut.diagram")
                    // every part on this piece, including the strips too thin to label
                    Text(Self.partsLine(plan.stock[i]))
                        .font(Theme.F.caption).foregroundStyle(Theme.textMuted)
                }
            }
            actions(rows)
        }
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: Theme.S.sm) {
            Label(L("How it's worked out"), systemImage: "function")
                .font(Theme.F.label).foregroundStyle(Theme.text)
            Text(L(state.boards
                   ? "Parts are cut longest first, each from the board with the least room left that still fits it. One saw kerf is left between parts."
                   : "Parts are placed largest first with straight cuts that run across the whole piece, as on a table saw or track saw. One saw kerf is left between parts. Turn off \"Parts can turn\" when the grain must run along the sheet's length."))
                .font(.system(size: 15)).foregroundStyle(Theme.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.S.lg)
        .card()
    }

    private var partsCard: some View {
        VStack(alignment: .leading, spacing: Theme.S.sm) {
            Text(L("Parts")).sectionHeader()
            VStack(spacing: 0) {
                ForEach($state.parts) { $part in
                    let i = state.parts.firstIndex { $0.id == part.id } ?? 0
                    if i > 0 { Divider().padding(.leading, 14) }
                    HStack(spacing: 6) {
                        TextField(L("Name"), text: $part.name)
                            .font(Theme.F.label)
                            .frame(width: 44)
                            .accessibilityIdentifier("cut.part.\(i).name")
                        box("part.\(i).length", $part.length, unit: nil, width: state.boards ? 120 : 74, placeholder: L("Length"))
                        if !state.boards {
                            Text("×").foregroundStyle(Theme.dim)
                            box("part.\(i).width", $part.width, unit: nil, width: 74, placeholder: L("Width"))
                        }
                        Spacer(minLength: 0)
                        box("part.\(i).qty", $part.qty, unit: "×", width: 44, pad: .numberPad, placeholder: "1")
                        Button {
                            state.parts.removeAll { $0.id == part.id }
                        } label: {
                            Image(systemName: "minus.circle.fill").font(.system(size: 20)).foregroundStyle(Theme.dim)
                        }
                        .buttonStyle(.plain)
                        .frame(width: 32, height: Theme.minTouch)
                        .accessibilityLabel(L("Remove part"))
                    }
                    .padding(.horizontal, 12)
                    .frame(minHeight: 58)
                }
                Divider().padding(.leading, 14)
                Button {
                    state.parts.append(CutList.Part(name: Self.nextName(state.parts), length: "", width: "", qty: "1"))
                } label: {
                    Label(L("Add part"), systemImage: "plus.circle.fill").font(Theme.F.label)
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                }
                .accessibilityIdentifier("cut.add")
            }
            .card()
            Text(String(format: L("Sizes in %@: length × width, then how many."), unit))
                .font(Theme.F.caption).foregroundStyle(Theme.textMuted)
        }
    }

    /// "Back · Side ×2 · Rail ×2", in the order the parts were placed.
    static func partsLine(_ parts: [CutList.Placed]) -> String {
        var order: [String] = [], counts: [String: Int] = [:]
        for p in parts {
            if counts[p.name] == nil { order.append(p.name) }
            counts[p.name, default: 0] += 1
        }
        return order.map { counts[$0]! > 1 ? "\($0) ×\(counts[$0]!)" : $0 }.joined(separator: " · ")
    }

    /// A, B, … Z, then AA, AB …
    static func nextName(_ parts: [CutList.Part]) -> String {
        let used = Set(parts.map(\.name))
        let letters = (65...90).compactMap { UnicodeScalar($0).map { String(Character($0)) } }
        for n in letters where !used.contains(n) { return n }
        for a in letters { for b in letters where !used.contains(a + b) { return a + b } }
        return "?"
    }

    private func line<Content: View>(_ label: String, @ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 10) {
            Text(label).font(Theme.F.body).foregroundStyle(Theme.text)
            Spacer(minLength: 8)
            content()
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 60)
    }

    private func box(_ key: String, _ text: Binding<String>, unit: String?, width: CGFloat = 96,
                     pad: UIKeyboardType = .decimalPad, placeholder: String = "0") -> some View {
        HStack(spacing: 5) {
            TextField(placeholder, text: text)
                .keyboardType(pad)
                .multilineTextAlignment(.trailing)
                .font(Theme.F.number(17))
                .focused($focus, equals: key)
                .padding(.horizontal, 8)
                .frame(width: width, height: Theme.fieldHeight)
                .background(Theme.field, in: RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Theme.R.sm, style: .continuous)
                    .stroke(focus == key ? Theme.accent : .clear, lineWidth: 2))
                .accessibilityIdentifier("cut.\(key)")
            if let unit, !unit.isEmpty { Text(unit).font(Theme.F.label).foregroundStyle(Theme.textMuted).fixedSize() }
        }
    }

    private func setFraction(_ frac: String, on key: String) {
        func apply(_ s: String) -> String {
            let whole = s.trimmingCharacters(in: .whitespaces).split(separator: " ").first.map(String.init) ?? ""
            return whole.isEmpty || whole.contains("/") ? frac : "\(whole) \(frac)"
        }
        switch key {
        case "stock.l": state.stockL = apply(state.stockL)
        case "stock.w": state.stockW = apply(state.stockW)
        case "stock.kerf": state.kerf = apply(state.kerf)
        default:
            let bits = key.split(separator: ".")
            guard bits.count == 3, let i = Int(bits[1]), state.parts.indices.contains(i) else { return }
            if bits[2] == "length" { state.parts[i].length = apply(state.parts[i].length) }
            if bits[2] == "width" { state.parts[i].width = apply(state.parts[i].width) }
        }
    }

    // MARK: save and share

    private func actions(_ rows: [ResultRow]) -> some View {
        HStack(spacing: Theme.S.md) {
            Button {
                guard !saved else { return }
                let item = SavedCalc(toolID: Catalog.cutListID, toolTitle: L("Cut List"), date: Date(),
                                     inputs: ["state": state.json], rows: rows)
                history.add(item, card: card(rows, date: item.date))
                saved = true
                AdService.shared.requestTrackingIfNeeded()
                if history.noteSaveAndCheckReview() {
                    Task { try? await Task.sleep(for: .seconds(1.5)); requestReview() }
                }
            } label: {
                Label(saved ? L("Saved") : L("Save"), systemImage: saved ? "checkmark" : "tray.and.arrow.down")
                    .frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .disabled(saved)
            .accessibilityIdentifier("calc.save")

            Button {
                sharing = true
                CardSharing.present(card: card(rows, date: Date()), text: shareText(rows))
                sharing = false
            } label: {
                Label(L("Share"), systemImage: "square.and.arrow.up").frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.bordered)
            .disabled(sharing)
            .accessibilityIdentifier("calc.share")
        }
    }

    private func sizeText(_ inches: Double) -> String {
        metric ? Fmt.num(inches * 25.4, 0) + " mm" : CutList.inchText(inches) + "\""
    }

    private func card(_ rows: [ResultRow], date: Date) -> UIImage? {
        guard let plan else { return nil }
        let stock = state.boards ? sizeText(plan.stockLength) : sizeText(plan.stockLength) + " × " + sizeText(plan.stockWidth)
        var inputs: [(label: String, value: String)] = [(state.boards ? L("Board") : L("Sheet"), stock)]
        if let k = MixedNumber.parse(state.kerf), k > 0 { inputs.append((L("Saw kerf"), sizeText(metric ? k / 25.4 : k))) }
        let picture = CutDiagramStrip(plan: plan, boards: state.boards).image()
        return ResultCard(title: L("Cut List"), symbol: "square.split.2x2", date: date, inputs: inputs,
                          rows: rows, model: picture).image()
    }

    private func shareText(_ rows: [ResultRow]) -> String {
        var lines = [L("Cut List")] + rows.map { "\($0.label): \($0.value)" }
        if let plan {
            for (i, parts) in plan.stock.enumerated() {
                let list = parts.map { p in
                    state.boards ? "\(p.name) \(sizeText(p.length))" : "\(p.name) \(sizeText(p.length)) × \(sizeText(p.width))"
                }
                lines.append("\(state.boards ? L("Board") : L("Sheet")) \(i + 1): " + list.joined(separator: ", "))
            }
        }
        return lines.joined(separator: "\n")
    }
}

// MARK: drawing

/// One colour per part name across the whole plan, so every "Side" looks the same on every
/// sheet and different parts never share a colour (until the palette runs out).
private func partColor(_ name: String, in plan: CutList.Plan) -> Color {
    let palette: [UInt32] = [0xE8B27A, 0x8FB3D9, 0x9CC7A4, 0xD9A3C6, 0xE6D27A, 0xA7D3CF, 0xC9B3E6, 0xE59A8C, 0xB8C4A0, 0xD6B89A]
    let names = Array(Set(plan.stock.flatMap { $0.map(\.name) })).sorted()
    let i = names.firstIndex(of: name) ?? 0
    return Color(UIColor(hex: palette[i % palette.count]))
}

/// One sheet or board, to scale, with each part named and sized when there is room.
struct CutDiagram: View {
    let plan: CutList.Plan
    let index: Int
    let boards: Bool
    let metric: Bool
    var showSizes = true

    var body: some View {
        let parts = plan.stock[index]
        let ratio = boards ? 1 : plan.stockLength / plan.stockWidth
        GeometryReader { geo in
            let scale = geo.size.width / plan.stockLength
            let h = boards ? geo.size.height : plan.stockWidth * scale
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Color(UIColor(hex: 0xD8CBB4)).opacity(0.35))
                    .overlay(OffcutHatch().stroke(Color.black.opacity(0.10), lineWidth: 1))
                    .frame(width: geo.size.width, height: h)
                    .clipped()
                ForEach(parts.indices, id: \.self) { i in
                    let p = parts[i]
                    let w = max(1, p.length * scale), ph = boards ? h : max(1, p.width * scale)
                    ZStack {
                        Rectangle().fill(partColor(p.name, in: plan))
                        Rectangle().stroke(Color.black.opacity(0.55), lineWidth: 1)
                        if w > 26 && ph > 16 {
                            VStack(spacing: 0) {
                                Text(p.name).font(.system(size: 13, weight: .heavy))
                                if showSizes && w > 70 && ph > 34 {
                                    Text(label(p)).font(.system(size: 10, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                                }
                            }
                            .foregroundStyle(Color.black.opacity(0.8))
                            .padding(2)
                        }
                    }
                    .frame(width: w, height: ph)
                    .offset(x: p.x * scale, y: boards ? 0 : p.y * scale)
                }
            }
            .frame(width: geo.size.width, height: h)
            .overlay(Rectangle().stroke(Color.black.opacity(0.7), lineWidth: 1.5))
        }
        .aspectRatio(boards ? nil : ratio, contentMode: .fit)
        .frame(height: boards ? 40 : nil)
        .environment(\.layoutDirection, .leftToRight)     // a cutting plan reads the same in Arabic
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.map(\.name).joined(separator: ", "))
    }

    private func label(_ p: CutList.Placed) -> String {
        func t(_ x: Double) -> String { metric ? Fmt.num(x * 25.4, 0) : CutList.inchText(x) }
        return boards ? t(p.length) : t(p.length) + "×" + t(p.width)
    }
}

/// Light diagonal hatching for the offcut area.
private struct OffcutHatch: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = -rect.height
        while x < rect.width {
            p.move(to: CGPoint(x: x, y: rect.maxY)); p.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += 10
        }
        return p
    }
}

/// The first sheets or boards side by side, sized for the result card's picture area.
struct CutDiagramStrip: View {
    let plan: CutList.Plan
    let boards: Bool

    var body: some View {
        let shown = Array(plan.stock.indices.prefix(boards ? 6 : 2))
        VStack(spacing: 10) {
            ForEach(shown, id: \.self) { i in
                CutDiagram(plan: plan, index: i, boards: boards, metric: Prefs.metric, showSizes: false)
            }
        }
        .padding(.horizontal, 22).padding(.top, 56).padding(.bottom, 16)
        .frame(width: ResultCard.width, height: 280)
        .background(Color(ModelView.backdrop))
    }

    @MainActor func image() -> UIImage? {
        let r = ImageRenderer(content: self)
        r.scale = 3
        return r.uiImage
    }
}

import SwiftUI

/// Feet-inch-fraction calculator. The expression is plain text ("12' 3 1/2\" + 4' 7/8\"")
/// built from the keypad and evaluated by `Expression` as it is typed.
struct FractionScreen: View {
    @Environment(HistoryStore.self) private var history
    @State private var text: String
    @State private var justEvaluated = false
    /// This session's finished sums, newest last. Tapping one brings it back to edit.
    @State private var tape: [ResultRow] = []

    init(restore: String? = nil) {
        _text = State(initialValue: restore ?? "")
    }

    private var result: Quantity? { Expression.evaluate(text) }

    private let keys: [[String]] = [
        ["'", "\"", "␣", "/"],
        ["7", "8", "9", "÷"],
        ["4", "5", "6", "×"],
        ["1", "2", "3", "−"],
        ["C", "0", ".", "+"],
    ]

    @Environment(\.horizontalSizeClass) private var hSize
    private var wide: Bool { hSize == .regular }

    var body: some View {
        Group {
            if wide {
                // iPad: answer and tape on the left, a keypad at a normal key size on the right
                HStack(alignment: .top, spacing: 24) {
                    VStack(spacing: 12) { display; tapeView }
                        .frame(maxWidth: .infinity)
                    keypad.frame(width: 460)
                }
                .frame(maxWidth: 1180)
                .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 12) { display; tapeView; keypad }
            }
        }
        .padding(wide ? 24 : 16)
        .background(Theme.page)
        .navigationTitle(L("Feet & Inches"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var keypad: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach(keys, id: \.self) { rowKeys in
                GridRow { ForEach(rowKeys, id: \.self) { key($0) } }
            }
            GridRow {
                key("⌫")
                Button { equals() } label: {
                    Text("=").font(.title.weight(.semibold))
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .foregroundStyle(.white)
                        .background(Theme.accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .gridCellColumns(3)
                .disabled(result == nil)
                .accessibilityIdentifier("key.equals")
            }
        }
    }

    private var display: some View {
        VStack(alignment: .trailing, spacing: 6) {
            Text(text.isEmpty ? "12' 3 1/2\" + 4' 7/8\"" : text)
                .font(.title3.monospacedDigit())
                .foregroundStyle(.white.opacity(text.isEmpty ? 0.3 : 0.75))
                .lineLimit(2).minimumScaleFactor(0.6)
                .accessibilityIdentifier("fraction.expression")
            Text(result?.display ?? (text.isEmpty ? "0" : "…"))
                .font(.system(size: 42, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.4)
                .accessibilityIdentifier("fraction.result")
            Text(result?.detail ?? " ")
                .font(.footnote.monospacedDigit()).foregroundStyle(.white.opacity(0.6))
                .lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .trailing)
        .padding(16)
        .background(Theme.slab, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    }

    private var tapeView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(tape.enumerated()), id: \.offset) { i, line in
                        Button { text = line.label; justEvaluated = false } label: {
                            HStack(alignment: .firstTextBaseline) {
                                Text(line.label).foregroundStyle(Theme.dim).lineLimit(1).minimumScaleFactor(0.7)
                                Spacer(minLength: 8)
                                Text(line.value).fontWeight(.semibold).foregroundStyle(Theme.ink)
                            }
                            .font(.subheadline.monospacedDigit())
                            .padding(.horizontal, 6).padding(.vertical, 7)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .id(i)
                        .accessibilityIdentifier("tape.\(i)")
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onChange(of: tape.count) { _, n in proxy.scrollTo(n - 1, anchor: .bottom) }
        }
    }

    private func key(_ k: String) -> some View {
        let isOp = Expression.operators.contains(Character(k))
        let isMark = ["'", "\"", "␣", "/", "C", "⌫"].contains(k)
        let label = k == "'" ? "ft '" : k == "\"" ? "in \"" : k == "␣" ? L("space") : k
        return Button { press(k) } label: {
            Text(label)
                .font(isMark && k.count == 1 && k != "/" && k != "C" && k != "⌫" ? .headline : .title2.weight(.medium))
                .frame(maxWidth: .infinity).frame(height: 56)
                .foregroundStyle(isOp ? Theme.accent : Theme.ink)
                .background(isMark || isOp ? Theme.field : Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("key.\(name(k))")
        .accessibilityLabel(accessibleName(k))
    }

    private func name(_ k: String) -> String {
        switch k {
        case "'": return "feet"
        case "\"": return "inches"
        case "␣": return "space"
        case "/": return "slash"
        case "÷": return "divide"
        case "×": return "times"
        case "−": return "minus"
        case "+": return "plus"
        case ".": return "point"
        case "C": return "clear"
        case "⌫": return "delete"
        default: return k
        }
    }

    private func accessibleName(_ k: String) -> String {
        ["'": "Feet", "\"": "Inches", "␣": "Space", "/": "Fraction bar", "C": "Clear", "⌫": "Delete"][k].map(L) ?? k
    }

    private func press(_ k: String) {
        switch k {
        case "C":
            text = ""
        case "⌫":
            if !text.isEmpty { text.removeLast() }
            text = text.trimmingCharacters(in: .whitespaces) == "" ? "" : text
        case "␣":
            if let last = text.last, last.isNumber { text.append(" ") }
        case "'":
            if let last = text.last, last.isNumber { text.append("' ") }
        case "\"":
            if let last = text.last, last.isNumber { text.append("\"") }
        case "+", "−", "×", "÷":
            let trimmed = text.trimmingCharacters(in: .whitespaces)
            guard let last = trimmed.last, !Expression.operators.contains(last) else { return }
            text = trimmed + " \(k) "
        default:
            if justEvaluated { text = "" }       // a digit after "=" starts a new sum
            text.append(k)
        }
        justEvaluated = false
    }

    private func equals() {
        guard let r = result else { return }
        guard !justEvaluated else { return }          // a second "=" must not save the sum twice
        let line = ResultRow(label: text, value: r.display)
        history.add(SavedCalc(toolID: Catalog.fractionID, toolTitle: L("Feet & Inches"), date: Date(),
                              inputs: ["expression": text], rows: [line]))
        tape.append(line)
        // Carry the answer forward for the next step: as feet-inches when that is exact,
        // otherwise as decimal inches so chained sums don't pick up 1/16" rounding.
        let plain = Fmt.plain(r.value)
        switch r.dim {
        case 0: text = plain
        case 1:
            let sixteenths = r.value * 16
            text = r.value >= 0 && abs(sixteenths - sixteenths.rounded()) < 1e-6 ? FtIn.format(inches: r.value) : plain + "\""
        default: break
        }
        justEvaluated = true
        AdService.shared.requestTrackingIfNeeded()
    }
}

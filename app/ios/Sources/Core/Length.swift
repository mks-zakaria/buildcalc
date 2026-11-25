import Foundation

/// Parses what a tradesperson types for a measurement: "3", "3.5", "1/2", "3 1/2", "3-1/2".
enum MixedNumber {
    static func parse(_ text: String) -> Double? {
        // Arabic-Indic digits and marks, as an Arabic keyboard types them, become plain digits.
        let arabic: [Character: Character] = [
            "٠": "0", "١": "1", "٢": "2", "٣": "3", "٤": "4", "٥": "5", "٦": "6", "٧": "7", "٨": "8", "٩": "9",
            "۰": "0", "۱": "1", "۲": "2", "۳": "3", "۴": "4", "۵": "5", "۶": "6", "۷": "7", "۸": "8", "۹": "9",
            "٫": ".", "٬": ",",
        ]
        let t = String(text.map { arabic[$0] ?? $0 })
            .trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard !t.isEmpty else { return nil }
        let parts = t.split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init)
        guard !parts.isEmpty, parts.count <= 2, !t.hasPrefix("-") else { return nil }
        if parts.count == 2 {
            guard let whole = plain(parts[0]), !parts[0].contains("."), let frac = fraction(parts[1]) else { return nil }
            return whole + frac
        }
        return fraction(parts[0]) ?? plain(parts[0])
    }

    private static func plain(_ s: String) -> Double? {
        guard !s.isEmpty, s.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == ".") }),
              s.filter({ $0 == "." }).count <= 1, s != "." else { return nil }
        return Double(s)
    }

    private static func fraction(_ s: String) -> Double? {
        let p = s.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard p.count == 2, let n = plain(p[0]), let d = plain(p[1]), d != 0 else { return nil }
        return n / d
    }
}

/// Feet-inch-fraction text, rounded to the nearest 1/16".
enum FtIn {
    static let precisionKey = "fractionDenominator"
    static let precisions = [8, 16, 32]
    /// Smallest fraction shown, chosen in Settings and remembered (1/16" unless changed).
    static var precision: Int {
        let saved = UserDefaults.standard.integer(forKey: precisionKey)
        return precisions.contains(saved) ? saved : 16
    }

    static func format(inches total: Double, denom: Int = FtIn.precision) -> String {
        guard total.isFinite else { return "—" }
        var n = Int((abs(total) * Double(denom)).rounded())
        let feet = n / (12 * denom)
        n -= feet * 12 * denom
        let whole = n / denom
        var num = n % denom, den = denom
        while num != 0 && num % 2 == 0 { num /= 2; den /= 2 }
        var s = total < 0 && (feet > 0 || whole > 0 || num > 0) ? "−" : ""
        if feet > 0 { s += "\(feet)' " }
        if num == 0 { s += "\(whole)\"" }
        else if whole == 0 && feet == 0 { s += "\(num)/\(den)\"" }
        else { s += "\(whole)-\(num)/\(den)\"" }
        return s
    }
}

/// Exact conversion factors to metric.
enum Metric {
    static let mPerIn = 0.0254
    static let m2PerSqFt = 0.09290304
    static let m3PerCuFt = 0.028316846592
    static let m3PerCuIn = 0.000016387064
    static let litresPerGal = 3.785411784
    static let tonnesPerShortTon = 0.90718474
}

enum Fmt {
    /// "1,234.5" (or "1 234,5"…, in the app's language) with at most `decimals` fraction digits,
    /// trailing zeros dropped.
    static func num(_ x: Double, _ decimals: Int = 2) -> String {
        guard x.isFinite else { return "—" }
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Prefs.locale
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = decimals
        return f.string(from: NSNumber(value: x)) ?? "\(x)"
    }

    /// A number the calculator itself can read back: no grouping, a dot for decimals.
    static func plain(_ x: Double) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.usesGroupingSeparator = false
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = 6
        return f.string(from: NSNumber(value: x)) ?? "\(x)"
    }

    /// An amount in the currency picked in Settings.
    static func money(_ x: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Prefs.locale
        f.currencyCode = Prefs.currency
        return f.string(from: NSNumber(value: x)) ?? "\(Prefs.currency) \(x)"
    }

    static func currencySymbol(_ code: String = Prefs.currency) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Prefs.locale
        f.currencyCode = code
        return f.currencySymbol ?? code
    }
}

/// A value with a length dimension: 0 = plain number, 1 = length, 2 = area, 3 = volume.
/// Stored in inches raised to `dim`.
struct Quantity: Equatable {
    var value: Double
    var dim: Int

    /// Main line shown on the calculator display.
    var display: String {
        switch dim {
        case 0: return Fmt.num(value, 4)
        case 1: return FtIn.format(inches: value)
        case 2: return Fmt.num(value / 144, 2) + " sq ft"
        case 3: return Fmt.num(value / 1728, 2) + " cu ft"
        default: return "—"
        }
    }

    /// Same value in the other units a job needs.
    var detail: String {
        switch dim {
        case 1: return "\(Fmt.num(value / 12, 3)) ft  ·  \(Fmt.num(value, 3)) in  ·  \(Fmt.num(value * 0.0254, 3)) m"
        case 2: return "\(Fmt.num(value, 1)) sq in  ·  \(Fmt.num(value / 1296, 2)) sq yd"
        case 3: return "\(Fmt.num(value / 46656, 2)) cu yd"
        default: return ""
        }
    }
}

/// Feet-inch-fraction arithmetic: "12' 3 1/2\" + 4' 7/8\"", "12' × 10' 6\" × 4\"".
/// Operators are + − × ÷ (the real minus sign, so "3-1/2" stays a mixed number).
enum Expression {
    static let operators: Set<Character> = ["+", "−", "×", "÷"]

    static func term(_ s: String) -> Quantity? {
        let t = s.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        guard t.contains("'") || t.contains("\"") else {
            return MixedNumber.parse(t).map { Quantity(value: $0, dim: 0) }
        }
        guard t.filter({ $0 == "'" }).count <= 1, t.filter({ $0 == "\"" }).count <= 1 else { return nil }
        var feet = 0.0, inches = 0.0
        var rest = t
        if let i = rest.firstIndex(of: "'") {
            guard let f = MixedNumber.parse(String(rest[..<i])) else { return nil }
            feet = f
            rest = String(rest[rest.index(after: i)...])
        }
        if let q = rest.firstIndex(of: "\"") {
            guard rest[rest.index(after: q)...].allSatisfy({ $0 == " " }) else { return nil }
            rest = String(rest[..<q])
        }
        rest = rest.trimmingCharacters(in: .whitespaces)
        if !rest.isEmpty {
            guard let n = MixedNumber.parse(rest) else { return nil }
            inches = n
        }
        return Quantity(value: feet * 12 + inches, dim: 1)
    }

    static func evaluate(_ text: String) -> Quantity? {
        var terms: [Quantity] = [], ops: [Character] = []
        var current = ""
        for ch in text {
            if operators.contains(ch) {
                guard let q = term(current) else { return nil }
                terms.append(q); ops.append(ch); current = ""
            } else {
                current.append(ch)
            }
        }
        guard let last = term(current) else { return nil }
        terms.append(last)

        // × and ÷ first
        var sumTerms: [Quantity] = [terms[0]], sumOps: [Character] = []
        for (i, op) in ops.enumerated() {
            let b = terms[i + 1]
            if op == "×" {
                let a = sumTerms.removeLast()
                sumTerms.append(Quantity(value: a.value * b.value, dim: a.dim + b.dim))
            } else if op == "÷" {
                guard b.value != 0 else { return nil }
                let a = sumTerms.removeLast()
                sumTerms.append(Quantity(value: a.value / b.value, dim: a.dim - b.dim))
            } else {
                sumTerms.append(b); sumOps.append(op)
            }
        }
        var result = sumTerms[0]
        for (i, op) in sumOps.enumerated() {
            let b = sumTerms[i + 1]
            guard b.dim == result.dim else { return nil }      // can't add feet to square feet
            result.value += op == "+" ? b.value : -b.value
        }
        guard (0...3).contains(result.dim), result.value.isFinite else { return nil }
        return result
    }
}

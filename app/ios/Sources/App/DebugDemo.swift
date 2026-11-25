#if DEBUG
/// Example inputs for simulator screenshots (`-screen <tool id> -demo`). Debug builds only.
enum DebugDemo {
    static let inputs: [String: [String: String]] = [
        "concrete": ["length.ft": "24", "width.ft": "12", "thickness": "4", "price": "165"],
        "gravel": ["length.ft": "30", "width.ft": "10", "depth": "3", "price": "45"],
        "drywall": ["length.ft": "52", "height.ft": "8", "ceiling": "168", "doors": "2", "windows": "2"],
        "roofing": ["length.ft": "42", "width.ft": "28", "pitch": "6"],
        "tile": ["length.ft": "12", "length.in": "6", "width.ft": "10", "tileLength": "12", "tileWidth": "24", "perBox": "8", "price": "3.49"],
        "paint": ["length.ft": "52", "height.ft": "8", "doors": "2", "windows": "2"],
        "lumber": ["thickness": "2", "width": "6", "length.ft": "12", "quantity": "24", "price": "1.15"],
        "framing": ["length.ft": "24", "extra": "4"],
        "stairs": ["rise.ft": "9", "rise.in": "1 1/2"],
        "block": ["length.ft": "40", "height.ft": "6", "price": "2.25"],
        "rebar": ["length.ft": "20", "width.ft": "10", "price": "0.85"],
        "rafters": ["span.ft": "24", "pitch": "8"],
        "convert": ["value": "12 1/2"],
    ]

    /// The same jobs in metric (`-units metric`).
    static let metric: [String: [String: String]] = [
        "concrete": ["length": "7.2", "width": "3.6", "price": "140"],
        "gravel": ["length": "9", "width": "3", "price": "40"],
        "block": ["length": "12", "height": "2", "price": "1.6"],
        "rebar": ["length": "6", "width": "3", "price": "1.2"],
        "drywall": ["length": "16", "ceiling": "16", "doors": "2", "windows": "2"],
        "roofing": ["length": "12", "width": "8.5"],
        "rafters": ["span": "7.5", "pitch": "35"],
        "framing": ["length": "7.2", "extra": "4"],
        "stairs": ["rise": "2.8"],
        "lumber": ["thickness": "45", "width": "145", "length": "4.2", "quantity": "24", "price": "420"],
        "tile": ["length": "3.8", "width": "3", "tileWidth": "60", "perBox": "6", "price": "29"],
        "paint": ["length": "16", "doors": "2", "windows": "2"],
        "convert": ["value": "3.5"],
    ]

    static func inputs(for calc: Calculator, metric: Bool) -> [String: String] {
        calc.defaults(metric: metric).merging((metric ? self.metric : inputs)[calc.id] ?? [:]) { $1 }
    }
}
#endif

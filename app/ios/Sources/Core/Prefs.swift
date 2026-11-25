import Foundation

/// The user's own choices from Settings. Nothing here is guessed from the phone, except the
/// language when the user leaves it on "Same as phone".
enum UnitSystem: String, CaseIterable, Identifiable {
    case imperial, metric
    var id: String { rawValue }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system, en, fr, de, es, it, pt, nl, pl, ar
    var id: String { rawValue }

    /// Each language written in itself, so anyone can find their own.
    var nativeName: String {
        switch self {
        case .system: return L("Same as phone")
        case .en: return "English"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .nl: return "Nederlands"
        case .pl: return "Polski"
        case .ar: return "العربية"
        }
    }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return L("Same as phone")
        case .light: return L("Light")
        case .dark: return L("Dark")
        }
    }
}

enum Prefs {
    static let unitsKey = "units"
    static let languageKey = "language"
    static let themeKey = "theme"
    static let currencyKey = "currency"

    static let currencies = ["USD", "EUR", "GBP", "CHF", "PLN", "SEK", "NOK", "DKK", "CZK", "HUF", "RON",
                             "SAR", "AED", "QAR", "KWD", "BHD", "OMR"]

    /// US units unless the user picked metric in Settings.
    static var metric: Bool { UserDefaults.standard.string(forKey: unitsKey) == UnitSystem.metric.rawValue }

    static var currency: String {
        let saved = UserDefaults.standard.string(forKey: currencyKey) ?? ""
        return currencies.contains(saved) ? saved : "USD"
    }

    /// The language the app shows: the one picked in Settings, or the phone's first language
    /// the app has, or English.
    static var languageCode: String {
        let chosen = UserDefaults.standard.string(forKey: languageKey) ?? AppLanguage.system.rawValue
        if let lang = AppLanguage(rawValue: chosen), lang != .system { return lang.rawValue }
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if let lang = AppLanguage(rawValue: code), lang != .system { return code }
        }
        return AppLanguage.en.rawValue
    }

    static var isRTL: Bool { languageCode == AppLanguage.ar.rawValue }

    /// Number and date formats for the app's language. Arabic keeps Western digits, which is
    /// what builders in the Gulf read on tapes, plans and price lists.
    static var locale: Locale {
        switch languageCode {
        case "en": return Locale(identifier: "en_US")
        case "ar": return Locale(identifier: "ar@numbers=latn")
        default: return Locale(identifier: languageCode)
        }
    }

    /// "Euro (€)" in the app's language.
    static func currencyName(_ code: String) -> String {
        let name = locale.localizedString(forCurrencyCode: code) ?? code
        let symbol = Fmt.currencySymbol(code)
        return symbol == code ? "\(name) (\(code))" : "\(name) (\(symbol))"
    }
}

/// Text in the language picked in Settings, which can differ from the phone's. Keys are the
/// English text; a missing translation shows the English.
enum Loc {
    private static var bundles: [String: Bundle] = [:]

    static func bundle(_ code: String) -> Bundle {
        if let cached = bundles[code] { return cached }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? Bundle.main
        bundles[code] = found
        return found
    }
}

func L(_ key: String) -> String {
    Loc.bundle(Prefs.languageCode).localizedString(forKey: key, value: key, table: nil)
}

func LF(_ key: String, _ args: CVarArg...) -> String {
    String(format: L(key), locale: Prefs.locale, arguments: args)
}

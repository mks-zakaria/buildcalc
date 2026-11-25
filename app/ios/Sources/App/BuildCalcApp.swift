import SwiftUI
import UIKit

@main
struct BuildCalcApp: App {
    @State private var history: HistoryStore = {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-reset") {       // UI tests start clean
            try? FileManager.default.removeItem(at: HistoryStore.defaultURL)
            try? FileManager.default.removeItem(at: HistoryStore.defaultURL.deletingLastPathComponent().appendingPathComponent("cards"))
            for key in [FtIn.precisionKey, Prefs.unitsKey, Prefs.languageKey, Prefs.themeKey, Prefs.currencyKey] {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        #endif
        return HistoryStore()
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(history)
                .onAppear { AdService.shared.start() }
        }
    }
}

enum Route: Hashable {
    case tool(String, restore: [String: String]?)
    case fraction(restore: String?)
    case cutList(restore: String?)
    case history
    case about
}

struct RootView: View {
    @State private var path: [Route] = []
    // The choices the whole app depends on. Changing one rebuilds the screens; the screen that
    // is open stays open, because the navigation path lives here.
    @AppStorage(Prefs.languageKey) private var language = AppLanguage.system.rawValue
    @AppStorage(Prefs.unitsKey) private var units = UnitSystem.imperial.rawValue
    @AppStorage(Prefs.currencyKey) private var currency = "USD"
    @AppStorage(Prefs.themeKey) private var theme = AppTheme.system.rawValue

    var body: some View {
        // The banner gets its own strip under the whole navigation stack. It is laid out below
        // the screens, never over them, so no button or result can end up behind an ad.
        VStack(spacing: 0) {
            screens.id("\(language)|\(units)|\(currency)")
            BannerSlot()
        }
        .background(Theme.page.ignoresSafeArea())
        .tint(Theme.accent)
        .environment(\.locale, Prefs.locale)
        .environment(\.layoutDirection, Prefs.isRTL ? .rightToLeft : .leftToRight)
        .task(id: theme) { applyTheme() }
        #if DEBUG
        .onAppear {
            // Simulator screenshots only: `-screen fraction|history|about|<tool id>`, plus `-demo`
            // for example inputs. Units and language come from `-units metric`, `-language fr`.
            let args = ProcessInfo.processInfo.arguments
            if let i = args.firstIndex(of: "-screen"), i + 1 < args.count {
                switch args[i + 1] {
                case "fraction": path = [.fraction(restore: nil)]
                case Catalog.cutListID: path = [.cutList(restore: args.contains("-demo") ? DebugDemo.cutList(metric: Prefs.metric) : nil)]
                case "history": path = [.history]
                case "about": path = [.about]
                default:
                    if let calc = Catalog.find(args[i + 1]) {
                        let demo = args.contains("-demo") ? DebugDemo.inputs(for: calc, metric: Prefs.metric) : nil
                        path = [.tool(calc.id, restore: demo)]
                    }
                }
            }
        }
        #endif
    }

    /// Light, dark, or whatever the phone uses. Set on the windows so the share sheet and
    /// alerts follow too.
    private func applyTheme() {
        let style: UIUserInterfaceStyle = theme == AppTheme.light.rawValue ? .light : theme == AppTheme.dark.rawValue ? .dark : .unspecified
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for window in scene.windows { window.overrideUserInterfaceStyle = style }
        }
    }

    private var screens: some View {
        NavigationStack(path: $path) {
            HomeScreen(path: $path)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .tool(let id, let restore):
                        if let calc = Catalog.find(id) { CalculatorScreen(calc: calc, restore: restore) }
                    case .fraction(let restore): FractionScreen(restore: restore)
                    case .cutList(let restore): CutListScreen(restore: restore)
                    case .history: HistoryScreen(path: $path)
                    case .about: AboutScreen()
                    }
                }
        }
    }
}

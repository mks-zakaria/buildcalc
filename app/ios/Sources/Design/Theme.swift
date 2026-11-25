import SwiftUI
import UIKit

enum Theme {
    private static func dyn(_ light: UIColor, _ dark: UIColor) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }

    /// Safety orange: reads on a dusty screen in daylight.
    static let accent = dyn(UIColor(red: 0.85, green: 0.33, blue: 0.04, alpha: 1), UIColor(red: 1.0, green: 0.55, blue: 0.20, alpha: 1))
    static let page = Color(UIColor.systemGroupedBackground)
    static let card = Color(UIColor.secondarySystemGroupedBackground)
    static let field = Color(UIColor.tertiarySystemFill)
    static let ink = Color(UIColor.label)
    static let dim = Color(UIColor.secondaryLabel)
    static let slab = dyn(UIColor(red: 0.13, green: 0.15, blue: 0.18, alpha: 1), UIColor(red: 0.17, green: 0.19, blue: 0.22, alpha: 1))

    static let radius: CGFloat = 14
}

extension View {
    func card() -> some View {
        self.background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    }
}

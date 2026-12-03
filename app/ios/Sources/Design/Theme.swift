import SwiftUI
import UIKit

/// "Jobsite Blueprint" design tokens. Source of truth: replica/design/tokens.json (light) and
/// tokens-dark.json (dark); every text/background pair passes WCAG AA there
/// (python3 ~/.claude/skills/replica-design/contrast.py). Change values there first, then here.
enum Theme {
    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    // MARK: colour roles
    static let bg = dyn(0xF2F3F5, 0x0C0F13)
    static let surface = dyn(0xFFFFFF, 0x171B21)
    static let field = dyn(0xEDEFF2, 0x222831)
    static let border = dyn(0xDCE0E5, 0x2C333C)
    static let borderInput = dyn(0x7C8593, 0x7A8492)
    static let text = dyn(0x111418, 0xF3F5F8)
    static let textMuted = dyn(0x545D69, 0xA0AAB8)
    /// Safety orange, darkened to pass AA as text on white (the old #D9540A did not).
    static let accent = dyn(0xC2410C, 0xFF8A3D)
    static let onAccent = dyn(0xFFFFFF, 0x1A0D04)
    /// The answer panel and the 3D stage: same deep blueprint slab in both appearances.
    static let slab = Color(UIColor(hex: 0x141A22))
    static let onSlab = Color.white
    static let onSlabMuted = Color(UIColor(hex: 0xA7B1BF))
    static let slabAccent = Color(UIColor(hex: 0xFF8A3D))
    static let grid = Color(UIColor(hex: 0x26303D))
    static let success = dyn(0x1E7A4B, 0x4CC38A)
    static let danger = dyn(0xBE2A2A, 0xFF6B6B)

    // MARK: older names, kept so every screen reads the same tokens
    static var page: Color { bg }
    static var card: Color { surface }
    static var ink: Color { text }
    static var dim: Color { textMuted }

    // MARK: type scale (tokens.json "type")
    enum F {
        static let caption = Font.system(size: 13, weight: .semibold)
        static let label = Font.system(size: 15, weight: .semibold)
        static let body = Font.system(size: 17)
        static let headline = Font.system(size: 20, weight: .bold)
        static let title = Font.system(size: 28, weight: .heavy)
        /// Every figure in the app: rounded, tabular, so columns of numbers line up.
        static func number(_ size: CGFloat = 22) -> Font { .system(size: size, weight: .bold, design: .rounded).monospacedDigit() }
        static let display = number(52)
    }

    // MARK: spacing, radius, layout
    enum S { static let xs: CGFloat = 4, sm: CGFloat = 8, md: CGFloat = 12, lg: CGFloat = 16, xl: CGFloat = 24, xxl: CGFloat = 32 }
    enum R { static let sm: CGFloat = 10, md: CGFloat = 14, lg: CGFloat = 20 }
    static let radius = R.md
    static let fieldHeight: CGFloat = 44
    static let minTouch: CGFloat = 48
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

extension View {
    func card() -> some View {
        self.background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.R.md, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.R.md, style: .continuous).stroke(Theme.border, lineWidth: 0.5))
    }

    /// The deep slab panel with a faint blueprint grid: the answer and the 3D stage.
    func slabPanel(radius: CGFloat = Theme.R.lg) -> some View {
        self.background {
            RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Theme.slab)
                // faint: a texture, not lines to read through
                .overlay(BlueprintGrid().stroke(Theme.grid.opacity(0.45), lineWidth: 0.5).clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous)))
        }
    }

    /// Section titles: small caps-style labels above a group (Home, results).
    func sectionHeader() -> some View {
        self.font(Theme.F.caption).foregroundStyle(Theme.textMuted).textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, Theme.S.xs)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A 20 pt blueprint grid.
struct BlueprintGrid: Shape {
    var cell: CGFloat = 20
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = rect.minX
        while x <= rect.maxX { p.move(to: CGPoint(x: x, y: rect.minY)); p.addLine(to: CGPoint(x: x, y: rect.maxY)); x += cell }
        var y = rect.minY
        while y <= rect.maxY { p.move(to: CGPoint(x: rect.minX, y: y)); p.addLine(to: CGPoint(x: rect.maxX, y: y)); y += cell }
        return p
    }
}

/// iPad: keeps a list at a comfortable reading width (about 760 pt) in the middle of a wide
/// screen, the way Settings does. iPhone layouts are untouched.
struct ReadableWidth: ViewModifier {
    @Environment(\.horizontalSizeClass) private var hSize
    func body(content: Content) -> some View {
        if hSize == .regular {
            GeometryReader { g in
                content.contentMargins(.horizontal, max(20, (g.size.width - 760) / 2), for: .scrollContent)
            }
        } else {
            content
        }
    }
}

extension View {
    func readableWidth() -> some View { modifier(ReadableWidth()) }
}

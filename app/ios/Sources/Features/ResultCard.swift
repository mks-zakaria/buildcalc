import SwiftUI
import UIKit

/// What a saved or shared result looks like as a picture, made to look good in a message
/// thread: the 3D model on a blueprint-grid stage, the answer in large type, the measurements
/// as chips, the breakdown as tiles, and the cost in its own band. Always the same dark look,
/// whatever the phone's appearance.
struct ResultCard: View {
    let title: String
    let symbol: String
    let date: Date
    /// Filled-in fields, already in the app's language and units.
    let inputs: [(label: String, value: String)]
    let rows: [ResultRow]
    /// The unit price the cost was figured at, such as "$165 per cu yd".
    var priceNote: String? = nil
    let model: UIImage?

    static let width: CGFloat = 360
    private let heroHeight: CGFloat = 280
    private let page = Color(ModelView.backdrop)
    private let deep = Color(red: 0.08, green: 0.09, blue: 0.11)
    private let tile = Color.white.opacity(0.07)
    private let dim = Color.white.opacity(0.58)
    private let accent = Color(red: 1.0, green: 0.52, blue: 0.16)
    private let accentDeep = Color(red: 0.86, green: 0.30, blue: 0.04)

    private var cost: ResultRow? { rows.first { $0.isCost == true } }
    private var details: [ResultRow] { rows.dropFirst().filter { $0.isCost != true } }
    private var chips: [(label: String, value: String)] { inputs }

    var body: some View {
        VStack(spacing: 0) {
            hero
            VStack(alignment: .leading, spacing: 16) {
                answer
                if !chips.isEmpty { chipRow }
                if !details.isEmpty { tiles }
                if let cost { costBand(cost) }
                footer
            }
            .padding(.horizontal, 20).padding(.top, model == nil ? 4 : 0).padding(.bottom, 18)
        }
        .frame(width: Self.width)
        .fixedSize(horizontal: false, vertical: true)
        .background(LinearGradient(colors: [page, deep], startPoint: .top, endPoint: .bottom))
        .environment(\.colorScheme, .dark)
        .environment(\.locale, Prefs.locale)
        .environment(\.layoutDirection, Prefs.isRTL ? .rightToLeft : .leftToRight)
    }

    // MARK: pieces

    /// The model on a blueprint grid that fades out behind it; the header sits on top.
    private var hero: some View {
        ZStack(alignment: .top) {
            if let model {
                Image(uiImage: model).resizable().scaledToFill()
                    .frame(width: Self.width, height: heroHeight).clipped()
                BlueprintGrid()
                    .stroke(Color.white.opacity(0.10), lineWidth: 0.5)
                    .frame(width: Self.width, height: heroHeight)
                    .mask(RadialGradient(colors: [.clear, .clear, .black], center: .center, startRadius: 40, endRadius: 230))
                // melt the bottom of the picture into the card
                LinearGradient(colors: [page.opacity(0), page], startPoint: .top, endPoint: .bottom)
                    .frame(height: 60).frame(maxHeight: heroHeight, alignment: .bottom)
            }
            HStack {
                Label {
                    Text(title.uppercased(with: Prefs.locale)).font(.system(size: 11, weight: .heavy)).tracking(1.4)
                } icon: {
                    Image(systemName: symbol).font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 11).padding(.vertical, 7)
                .background(LinearGradient(colors: [accent, accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: Capsule())
                Spacer()
                Text(date, format: .dateTime.month(.abbreviated).day().year())
                    .font(.system(size: 11, weight: .medium)).foregroundStyle(dim)
            }
            .padding(.horizontal, 20).padding(.top, 18)
        }
        .frame(height: model == nil ? 62 : heroHeight)
    }

    private var answer: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let first = rows.first {
                Text(first.label.uppercased(with: Prefs.locale))
                    .font(.system(size: 12, weight: .bold)).tracking(1.6).foregroundStyle(accent)
                Text(first.value)
                    .font(.system(size: 58, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white).minimumScaleFactor(0.45).lineLimit(1)
            }
        }
    }

    private var chipRow: some View {
        Flow(spacing: 6) {
            ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                HStack(spacing: 5) {
                    Text(chip.label).foregroundStyle(dim)
                    Text(chip.value).fontWeight(.semibold).foregroundStyle(.white)
                }
                .font(.system(size: 11.5))
                .padding(.horizontal, 9).padding(.vertical, 5)
                .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
            }
        }
    }

    /// Two tiles a row; an odd one out gets the full width.
    private var tiles: some View {
        VStack(spacing: 8) {
            ForEach(Array(stride(from: 0, to: details.count, by: 2)), id: \.self) { i in
                HStack(spacing: 8) {
                    tileView(details[i])
                    if i + 1 < details.count { tileView(details[i + 1]) }
                }
            }
        }
    }

    private func tileView(_ r: ResultRow) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(r.label).font(.system(size: 11.5, weight: .medium)).foregroundStyle(dim).lineLimit(1).minimumScaleFactor(0.7)
            Text(r.value).font(.system(size: 20, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 13).padding(.vertical, 11)
        .background(tile, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func costBand(_ cost: ResultRow) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(L("Estimated cost").uppercased(with: Prefs.locale)).font(.system(size: 11, weight: .heavy)).tracking(1.2).foregroundStyle(.white.opacity(0.92))
                if let priceNote {
                    Text(LF("at %@", priceNote)).font(.system(size: 12, weight: .medium)).foregroundStyle(.white.opacity(0.82))
                }
            }
            Spacer(minLength: 10)
            Text(cost.value).font(.system(size: 30, weight: .heavy, design: .rounded)).monospacedDigit()
                .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .background(LinearGradient(colors: [accent, accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Image(systemName: "ruler.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(LinearGradient(colors: [accent, accentDeep], startPoint: .top, endPoint: .bottom),
                            in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            VStack(alignment: .leading, spacing: 0) {
                Text(Self.appName).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                Text(L("Estimate only. Check quantities with your supplier.")).font(.system(size: 9.5)).foregroundStyle(dim)
            }
            Spacer()
        }
        .padding(.top, 2)
    }

    static var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Build Calc"
    }

    /// The card as a 1080-pixel-wide image.
    @MainActor
    func image() -> UIImage? {
        // Measure the card at its real width first: the chips wrap, so its height depends on it.
        let host = UIHostingController(rootView: self)
        let fitted = host.sizeThatFits(in: CGSize(width: Self.width, height: .greatestFiniteMagnitude))
        let renderer = ImageRenderer(content: self.frame(width: Self.width, height: fitted.height.rounded(.up), alignment: .top))
        renderer.proposedSize = ProposedViewSize(width: Self.width, height: fitted.height.rounded(.up))
        renderer.scale = 3
        renderer.isOpaque = true
        return renderer.uiImage
    }
}

/// Graph-paper lines every 20 points, a heavier feel left to the stroke that draws them.
private struct BlueprintGrid: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = rect.minX
        while x <= rect.maxX { p.move(to: CGPoint(x: x, y: rect.minY)); p.addLine(to: CGPoint(x: x, y: rect.maxY)); x += 20 }
        var y = rect.minY
        while y <= rect.maxY { p.move(to: CGPoint(x: rect.minX, y: y)); p.addLine(to: CGPoint(x: rect.maxX, y: y)); y += 20 }
        return p
    }
}

/// Lays chips out left to right and wraps to the next line when the row is full.
private struct Flow: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > width { x = 0; y += rowHeight + spacing; rowHeight = 0 }
            x += s.width + spacing; rowHeight = max(rowHeight, s.height); widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > bounds.minX && x + s.width > bounds.maxX { x = bounds.minX; y += rowHeight + spacing; rowHeight = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing; rowHeight = max(rowHeight, s.height)
        }
    }
}

/// The system share sheet for a card, with the same numbers as text for apps that take text.
@MainActor
enum CardSharing {
    static func present(card: UIImage?, text: String) {
        guard let top = AdService.topViewController() else { return }
        var items: [Any] = []
        if let card { items.append(card) }
        items.append(text)
        top.present(UIActivityViewController(activityItems: items, applicationActivities: nil), animated: true)
    }
}

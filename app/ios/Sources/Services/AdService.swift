import Foundation
import GoogleMobileAds
import UserMessagingPlatform
import AppTrackingTransparency
import UIKit
import SwiftUI
import Observation

/// The only file that knows the ad SDK. Same order as Kalimat's approved build:
/// UMP consent → (if ads may be requested) start the SDK → load ads. The ATT prompt is
/// separate and fires straight from the user's first Save tap, with no screen in front of it
/// (APP-STORE-REVIEW.md ⛔1).
///
/// Ad policy:
/// - banner: one, pinned under the navigation stack, hidden while the keyboard is up
/// - interstitial: only when leaving a calculator that showed a result, at most every 3rd
///   time and 180 s apart, never on the first two
@MainActor
@Observable
final class AdService: NSObject {
    static let shared = AdService()

    // Debug builds (simulators, the developer's phone, UI tests) use Google's published demo
    // units so nobody ever loads or taps a live ad. Release builds must use this app's own units.
    enum Unit {
        #if DEBUG
        static let banner = "ca-app-pub-3940256099942544/2435281174"
        static let interstitial = "ca-app-pub-3940256099942544/4411468910"
        #else
        // AdMob app "Truss: Construction Calculator" ca-app-pub-4306191597700064~8952502064
        static let banner = "ca-app-pub-4306191597700064/7083605360"          // Truss Banner
        static let interstitial = "ca-app-pub-4306191597700064/1250106016"    // Truss Interstitial
        #endif
    }
    static let interstitialEvery = 3
    static let interstitialMinSeconds: TimeInterval = 180

    private(set) var canRequestAds = false
    private(set) var privacyOptionsRequired = false

    private var interstitial: InterstitialAd?
    private var finishedSinceInterstitial = 0
    private var lastInterstitial = Date.distantPast
    private var started = false

    /// UI tests pass `-uitest` (debug builds only) so no consent form, ATT alert or ad covers
    /// the screen they are checking.
    var isUITest: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-uitest")
        #else
        false
        #endif
    }

    func start() {
        guard !started, !isUITest else { return }
        started = true
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { [weak self] error in
            if let error { print("[Ads] consent info update failed: \(error)") }
            Task { @MainActor in
                guard let self else { return }
                if let root = Self.topViewController() {
                    try? await ConsentForm.loadAndPresentIfRequired(from: root)
                }
                self.privacyOptionsRequired =
                    ConsentInformation.shared.privacyOptionsRequirementStatus == .required
                self.startSDKIfAllowed()
            }
        }
        startSDKIfAllowed()      // consent from a previous launch may already allow ads
    }

    private func startSDKIfAllowed() {
        guard ConsentInformation.shared.canRequestAds, !canRequestAds else { return }
        MobileAds.shared.start { [weak self] _ in
            Task { @MainActor in
                self?.canRequestAds = true
                self?.loadInterstitial()
            }
        }
    }

    /// Lets the user change their consent choices (required in some regions).
    func showPrivacyOptions() {
        guard let root = Self.topViewController() else { return }
        Task { try? await ConsentForm.presentPrivacyOptionsForm(from: root) }
    }

    /// Asked once, from the first Save tap. No pre-screen.
    func requestTrackingIfNeeded() {
        guard !isUITest, ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return }
        ATTrackingManager.requestTrackingAuthorization { _ in }
    }

    private func loadInterstitial() {
        guard canRequestAds else { return }
        InterstitialAd.load(with: Unit.interstitial, request: Request()) { [weak self] ad, error in
            if let error { print("[Ads] interstitial load failed: \(error)") }
            Task { @MainActor in
                guard let self else { return }
                self.interstitial = ad
                self.interstitial?.fullScreenContentDelegate = self
            }
        }
    }

    /// Call when the user leaves a calculator that showed a result.
    func calculationFinished() {
        finishedSinceInterstitial += 1
        guard !isUITest,
              finishedSinceInterstitial >= Self.interstitialEvery,
              Date().timeIntervalSince(lastInterstitial) >= Self.interstitialMinSeconds,
              let ad = interstitial, let root = Self.topViewController() else { return }
        finishedSinceInterstitial = 0
        lastInterstitial = Date()
        ad.present(from: root)
    }

    static var keyWindow: UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        return scene?.windows.first { $0.isKeyWindow } ?? scene?.windows.first
    }

    static func topViewController() -> UIViewController? {
        var vc = keyWindow?.rootViewController
        while let presented = vc?.presentedViewController { vc = presented }
        return vc
    }
}

extension AdService: FullScreenContentDelegate {
    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        Task { @MainActor in self.loadInterstitial() }
    }

    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        Task { @MainActor in self.loadInterstitial() }
    }
}

// MARK: banner

/// One anchored adaptive banner. Takes no space until consent allows ads, and steps aside
/// while the keyboard is up so it never sits between the form and the keys.
struct BannerSlot: View {
    @State private var keyboardUp = false

    var body: some View {
        let ads = AdService.shared
        Group {
            if ads.canRequestAds && !keyboardUp {
                let width = AdService.keyWindow?.bounds.width ?? 320
                let size = currentOrientationAnchoredAdaptiveBanner(width: width)
                BannerRepresentable(size: size)
                    .frame(width: size.size.width, height: size.size.height)
                    .frame(maxWidth: .infinity)
                    .background(Theme.page)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardUp = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardUp = false }
    }
}

private struct BannerRepresentable: UIViewRepresentable {
    let size: AdSize

    func makeUIView(context: Context) -> BannerView {
        let view = BannerView(adSize: size)
        view.adUnitID = AdService.Unit.banner
        view.rootViewController = AdService.topViewController()
        view.load(Request())
        return view
    }

    func updateUIView(_ view: BannerView, context: Context) {}
}

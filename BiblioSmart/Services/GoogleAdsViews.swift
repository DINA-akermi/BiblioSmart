import SwiftUI
import GoogleMobileAds
import UIKit

struct BannerAdView: UIViewRepresentable {
    // ID de test Google officiel pour une bannière iOS.
    private let adUnitID = "ca-app-pub-3940256099942544/2435281174"

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.adUnitID = adUnitID
        banner.rootViewController = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.rootViewController
        banner.load(Request())
        return banner
    }
    func updateUIView(_ uiView: BannerView, context: Context) {}
}

@MainActor
final class InterstitialAdManager: ObservableObject {
    private var ad: InterstitialAd?
    private let testID = "ca-app-pub-3940256099942544/4411468910"

    func load() async {
        do { ad = try await InterstitialAd.load(with: testID, request: Request()) }
        catch { print("Interstitial non chargé : \(error.localizedDescription)") }
    }

    func show() {
        guard let ad,
              let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else { return }
        ad.present(from: root)
        self.ad = nil
        Task { await load() }
    }
}

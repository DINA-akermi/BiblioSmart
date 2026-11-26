import SwiftUI
import FirebaseCore
import GoogleMobileAds

@main
struct BiblioSmartApp: App {
    @StateObject private var auth = AuthViewModel()
    @StateObject private var settings = AppSettings()

    init() {
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        }
        MobileAds.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(settings)
                .preferredColorScheme(settings.darkMode ? .dark : .light)
        }
    }
}

import SwiftUI

final class AppSettings: ObservableObject {
    @AppStorage("biblio_dark_mode") var darkMode = false
    @AppStorage("biblio_language") var language = "fr"
}

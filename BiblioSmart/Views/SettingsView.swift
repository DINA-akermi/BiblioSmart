import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        Form {
            Section("Apparence") {
                Toggle("Mode sombre", isOn: $settings.darkMode)
            }
            Section("Langue") {
                Picker("Langue de l'application", selection: $settings.language) {
                    Text("Français").tag("fr")
                    Text("English").tag("en")
                    Text("العربية").tag("ar")
                }
                Text("La préférence est mémorisée. Les traductions complètes doivent être ajoutées dans Localizable.xcstrings.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Paramètres")
    }
}

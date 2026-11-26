import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @State private var showAbout = false

    var body: some View {
        Form {
            Section("Mon compte") {
                Label(auth.user?.displayName ?? "Étudiant", systemImage: "person.crop.circle")
                LabeledContent("Email", value: auth.user?.email ?? "Non disponible")
            }
            Section {
                NavigationLink("Paramètres", destination: SettingsView())
                NavigationLink("À propos", destination: AboutView())
                Button("Se déconnecter", role: .destructive) { auth.logout() }
            }
        }
        .navigationTitle("Profil")
    }
}

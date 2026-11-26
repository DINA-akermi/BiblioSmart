import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthViewModel
    let showRegister: () -> Void
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("BiblioSmart 📚").font(.largeTitle.bold())
                    Text("Connectez-vous à votre bibliothèque.")
                        .foregroundStyle(.secondary)
                }
                Section("Connexion") {
                    TextField("Adresse email", text: $email)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never)
                    SecureField("Mot de passe", text: $password)
                }
                Section {
                    Button {
                        guard email.contains("@"), password.count >= 6 else {
                            auth.errorMessage = "Saisissez un email valide et un mot de passe d'au moins 6 caractères."
                            return
                        }
                        Task { await auth.login(email: email, password: password) }
                    } label: {
                        if auth.isLoading { ProgressView() }
                        else { Text("Se connecter").frame(maxWidth: .infinity) }
                    }
                    .disabled(auth.isLoading)
                    Button("Continuer avec Google") {
                        Task { await auth.googleLogin() }
                    }
                    Button("Créer un compte", action: showRegister)
                }
            }
            .navigationTitle("Connexion")
        }
    }
}

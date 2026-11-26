import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var auth: AuthViewModel
    let onBack: () -> Void
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmation = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Créer un compte") {
                    TextField("Nom complet", text: $name)
                    TextField("Adresse email", text: $email)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never)
                    SecureField("Mot de passe (6 caractères minimum)", text: $password)
                    SecureField("Confirmer le mot de passe", text: $confirmation)
                }
                Section {
                    Button {
                        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
                              email.contains("@"), password.count >= 6,
                              password == confirmation else {
                            auth.errorMessage = "Vérifiez le nom, l'email et les deux mots de passe."
                            return
                        }
                        Task { await auth.register(name: name, email: email, password: password) }
                    } label: {
                        if auth.isLoading { ProgressView() }
                        else { Text("Créer mon compte").frame(maxWidth: .infinity) }
                    }
                    Button("Retour à la connexion", action: onBack)
                }
            }
            .navigationTitle("Inscription")
        }
    }
}

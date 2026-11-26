import SwiftUI

struct AddBookView: View {
    @State private var title = ""
    @State private var author = ""
    @State private var category = "Roman"
    @State private var details = ""
    @State private var quantity = "1"
    @State private var loading = false
    @State private var message: String?
    @State private var success = false
    private let store = FirestoreService()
    private let categories = ["Roman", "Informatique", "Science", "Histoire", "Éducation"]

    var body: some View {
        Form {
            Section("Informations du livre") {
                TextField("Titre", text: $title)
                TextField("Auteur", text: $author)
                Picker("Catégorie", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                TextField("Description", text: $details, axis: .vertical).lineLimit(3...5)
                TextField("Nombre d'exemplaires", text: $quantity).keyboardType(.numberPad)
            }
            Section {
                Button {
                    Task { await save() }
                } label: {
                    if loading { ProgressView() }
                    else { Text("Enregistrer dans Firestore").frame(maxWidth: .infinity) }
                }
                .disabled(loading)
            }
        }
        .navigationTitle("Ajouter un livre")
        .alert(success ? "Succès" : "Erreur", isPresented: Binding(
            get: { message != nil }, set: { if !$0 { message = nil } }
        )) {
            Button("OK", role: .cancel) { message = nil }
        } message: { Text(message ?? "") }
    }

    @MainActor
    private func save() async {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let a = author.trimmingCharacters(in: .whitespacesAndNewlines)
        let d = details.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !a.isEmpty, !d.isEmpty,
              let q = Int(quantity), q > 0 else {
            success = false
            message = "Remplissez tous les champs et saisissez une quantité supérieure à zéro."
            return
        }
        loading = true
        defer { loading = false }
        do {
            try await store.addBook(Book(title: t, author: a, category: category,
                                         details: d, quantity: q))
            success = true; message = "Livre enregistré dans Firestore."
            title = ""; author = ""; details = ""; quantity = "1"; category = "Roman"
        } catch {
            success = false; message = "Enregistrement impossible : \(error.localizedDescription)"
        }
    }
}

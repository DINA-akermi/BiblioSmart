import SwiftUI

struct SearchBooksView: View {
    @State private var query = ""
    @State private var results: [OpenLibraryBook] = []
    @State private var loading = false
    @State private var error: String?
    private let api = BookAPIService()

    var body: some View {
        VStack {
            HStack {
                TextField("Titre ou auteur", text: $query)
                    .textFieldStyle(.roundedBorder).submitLabel(.search)
                    .onSubmit { Task { await search() } }
                Button { Task { await search() } } label: { Image(systemName: "magnifyingglass") }
                    .disabled(query.trimmingCharacters(in: .whitespaces).isEmpty || loading)
            }.padding()
            if loading { ProgressView("Recherche…").padding() }
            else if let error {
                ContentUnavailableView("Recherche", systemImage: "exclamationmark",
                                       description: Text(error))
            } else if results.isEmpty {
                ContentUnavailableView("Rechercher un livre", systemImage: "books.vertical",
                                       description: Text("Les résultats viennent de l'API Open Library."))
            } else {
                List(results) { book in
                    VStack(alignment: .leading) {
                        Text(book.title).font(.headline)
                        Text(book.author_name?.joined(separator: ", ") ?? "Auteur inconnu")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
        }
        .navigationTitle("Recherche API")
    }

    @MainActor
    private func search() async {
        loading = true; error = nil
        defer { loading = false }
        do {
            results = try await api.search(query)
            if results.isEmpty { error = "Aucun résultat. Essayez un autre terme." }
        } catch { error = error.localizedDescription }
    }
}

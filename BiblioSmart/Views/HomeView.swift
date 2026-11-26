import SwiftUI

struct HomeView: View {
    @State private var books: [Book] = []
    @State private var loading = false
    @State private var error: String?
    private let store = FirestoreService()
    @StateObject private var interstitial = InterstitialAdManager()

    var body: some View {
        VStack(spacing: 0) {
            if loading { ProgressView("Chargement des livres…").padding() }
            if let error {
                ContentUnavailableView("Impossible de charger", systemImage: "wifi.exclamationmark",
                                       description: Text(error))
            } else if !loading && books.isEmpty {
                ContentUnavailableView("Bibliothèque vide", systemImage: "books.vertical",
                                       description: Text("Ajoutez un livre avec l'onglet Ajouter."))
            } else {
                List(books) { book in
                    NavigationLink {
                        BookDetailView(book: book)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(book.title).font(.headline)
                            Text(book.author).foregroundStyle(.secondary)
                            Text("\(book.category) • \(book.quantity) exemplaire(s)")
                                .font(.caption)
                        }
                    }
                }
            }
            BannerAdView().frame(height: 50)
        }
        .navigationTitle("BiblioSmart 📚")
        .toolbar {
            Button { Task { await load() } } label: { Image(systemName: "arrow.clockwise") }
        }
        .task { await load(); await interstitial.load() }
    }

    @MainActor
    private func load() async {
        loading = true; error = nil
        defer { loading = false }
        do { books = try await store.fetchBooks() }
        catch { self.error = "Vérifiez Firebase et les règles Firestore : \(error.localizedDescription)" }
    }
}

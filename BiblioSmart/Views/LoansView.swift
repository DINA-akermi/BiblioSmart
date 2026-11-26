import SwiftUI

struct LoansView: View {
    @State private var loans: [Loan] = []
    @State private var loading = false
    @State private var error: String?
    private let store = FirestoreService()

    var body: some View {
        Group {
            if loading { ProgressView("Chargement des emprunts…") }
            else if let error {
                ContentUnavailableView("Erreur", systemImage: "exclamationmark.triangle",
                                       description: Text(error))
            } else if loans.isEmpty {
                ContentUnavailableView("Aucun emprunt", systemImage: "book",
                                       description: Text("Vos emprunts apparaîtront ici."))
            } else {
                List(loans) { loan in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(loan.bookTitle).font(.headline)
                        Text("Emprunteur : \(loan.borrowerName)")
                        Text("Retour prévu : \(loan.returnDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Mes emprunts")
        .task { await load() }
        .toolbar { Button { Task { await load() } } label: { Image(systemName: "arrow.clockwise") } }
    }

    @MainActor
    private func load() async {
        loading = true; error = nil
        defer { loading = false }
        do { loans = try await store.fetchLoans() }
        catch { self.error = error.localizedDescription }
    }
}

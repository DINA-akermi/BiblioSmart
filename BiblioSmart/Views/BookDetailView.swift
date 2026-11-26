import SwiftUI

struct BookDetailView: View {
    let book: Book
    @State private var borrower = ""
    @State private var borrowDate = Date()
    @State private var returnDate = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    @State private var message: String?
    @State private var success = false
    private let store = FirestoreService()

    var body: some View {
        Form {
            Section("Détails") {
                LabeledContent("Titre", value: book.title)
                LabeledContent("Auteur", value: book.author)
                LabeledContent("Catégorie", value: book.category)
                LabeledContent("Disponibles", value: "\(book.quantity)")
                Text(book.details)
            }
            Section("Formulaire d'emprunt") {
                TextField("Nom de l'étudiant", text: $borrower)
                DatePicker("Date d'emprunt", selection: $borrowDate, displayedComponents: .date)
                DatePicker("Date de retour", selection: $returnDate, in: borrowDate..., displayedComponents: .date)
                Button("Confirmer l'emprunt") { Task { await borrow() } }
            }
        }
        .navigationTitle("Détails")
        .alert(success ? "Succès" : "Information", isPresented: Binding(
            get: { message != nil }, set: { if !$0 { message = nil } }
        )) { Button("OK", role: .cancel) { message = nil } } message: { Text(message ?? "") }
    }

    @MainActor
    private func borrow() async {
        guard !borrower.trimmingCharacters(in: .whitespaces).isEmpty else {
            success = false; message = "Saisissez le nom de l'étudiant."; return
        }
        guard returnDate >= borrowDate else {
            success = false; message = "La date de retour doit être après la date d'emprunt."; return
        }
        do {
            let loan = Loan(bookTitle: book.title, borrowerName: borrower,
                            borrowDate: borrowDate, returnDate: returnDate)
            try await store.addLoan(loan)
            success = true; message = "Demande d'emprunt enregistrée."
            borrower = ""
        } catch {
            success = false; message = error.localizedDescription
        }
    }
}

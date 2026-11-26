import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirestoreService {
    private let db = Firestore.firestore()

    func addBook(_ book: Book) async throws {
        try db.collection("books").document(book.id).setData(from: book)
    }

    func fetchBooks() async throws -> [Book] {
        let snapshot = try await db.collection("books").order(by: "title").getDocuments()
        return try snapshot.documents.map { try $0.data(as: Book.self) }
    }

    func saveFavorite(bookID: String, isFavorite: Bool) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "BiblioSmart", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "Connectez-vous pour gérer vos favoris."])
        }
        let ref = db.collection("users").document(uid).collection("favorites").document(bookID)
        if isFavorite {
            try await ref.setData(["bookID": bookID, "createdAt": FieldValue.serverTimestamp()])
        } else {
            try await ref.delete()
        }
    }

    func addLoan(_ loan: Loan) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "BiblioSmart", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "Connectez-vous pour emprunter un livre."])
        }
        try db.collection("users").document(uid).collection("loans")
            .document(loan.id).setData(from: loan)
    }

    func fetchLoans() async throws -> [Loan] {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        let snap = try await db.collection("users").document(uid)
            .collection("loans").order(by: "borrowDate", descending: true).getDocuments()
        return try snap.documents.map { try $0.data(as: Loan.self) }
    }
}

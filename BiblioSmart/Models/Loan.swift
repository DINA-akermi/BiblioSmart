import Foundation

struct Loan: Identifiable, Codable {
    var id: String = UUID().uuidString
    var bookTitle: String
    var borrowerName: String
    var borrowDate: Date
    var returnDate: Date
    var returned: Bool = false
}

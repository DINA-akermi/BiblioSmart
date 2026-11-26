import Foundation
import FirebaseFirestore

struct Book: Identifiable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var author: String
    var category: String
    var details: String
    var quantity: Int
}

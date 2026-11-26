import Foundation

struct OpenLibraryResponse: Decodable { let docs: [OpenLibraryBook] }
struct OpenLibraryBook: Decodable, Identifiable {
    var id: String { key }
    let key: String
    let title: String
    let author_name: [String]?
}

final class BookAPIService {
    func search(_ query: String) async throws -> [OpenLibraryBook] {
        var c = URLComponents(string: "https://openlibrary.org/search.json")!
        c.queryItems = [URLQueryItem(name: "q", value: query),
                        URLQueryItem(name: "limit", value: "20")]
        let (data, response) = try await URLSession.shared.data(from: c.url!)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(OpenLibraryResponse.self, from: data).docs
    }
}

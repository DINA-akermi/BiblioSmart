import SwiftUI
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var user: User? = Auth.auth().currentUser
    @Published var isLoading = false
    @Published var errorMessage: String?
    private let service = AuthService()

    func register(name: String, email: String, password: String) async {
        await perform { try await self.service.register(name: name, email: email, password: password) }
    }
    func login(email: String, password: String) async {
        await perform { try await self.service.login(email: email, password: password) }
    }
    func googleLogin() async {
        await perform { try await self.service.googleLogin() }
    }
    func logout() {
        do { try service.logout(); user = nil }
        catch { errorMessage = error.localizedDescription }
    }
    private func perform(_ action: () async throws -> Void) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do { try await action(); user = Auth.auth().currentUser }
        catch { errorMessage = error.localizedDescription }
    }
}

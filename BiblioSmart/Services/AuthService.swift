import Foundation
import FirebaseAuth
import GoogleSignIn
import FirebaseCore
import UIKit

enum AppAuthError: LocalizedError {
    case firebaseNotConfigured
    var errorDescription: String? {
        "Firebase n'est pas configuré. Ajoutez GoogleService-Info.plist dans la cible BiblioSmart."
    }
}

final class AuthService {
    private var ready: Bool {
        FirebaseApp.app() != nil
    }

    func register(name: String, email: String, password: String) async throws {
        guard ready else { throw AppAuthError.firebaseNotConfigured }
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let change = result.user.createProfileChangeRequest()
        change.displayName = name
        try await change.commitChanges()
    }

    func login(email: String, password: String) async throws {
        guard ready else { throw AppAuthError.firebaseNotConfigured }
        _ = try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func logout() throws {
        guard ready else { throw AppAuthError.firebaseNotConfigured }
        try Auth.auth().signOut()
    }

    func googleLogin() async throws {
        guard ready else { throw AppAuthError.firebaseNotConfigured }
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw AppAuthError.firebaseNotConfigured
        }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            throw URLError(.cannotFindHost)
        }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: root)
        guard let idToken = result.user.idToken?.tokenString else {
            throw URLError(.userAuthenticationRequired)
        }
        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        _ = try await Auth.auth().signIn(with: credential)
    }
}

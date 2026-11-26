import SwiftUI

struct RootView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @State private var showRegister = false

    var body: some View {
        Group {
            if auth.user != nil {
                MainTabView()
            } else if showRegister {
                RegisterView { showRegister = false }
            } else {
                LoginView { showRegister = true }
            }
        }
        .animation(.easeInOut, value: auth.user?.uid)
        .alert("Erreur", isPresented: Binding(
            get: { auth.errorMessage != nil },
            set: { if !$0 { auth.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { auth.errorMessage = nil }
        } message: {
            Text(auth.errorMessage ?? "")
        }
    }
}

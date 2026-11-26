import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Accueil", systemImage: "house") }
            NavigationStack { AddBookView() }
                .tabItem { Label("Ajouter", systemImage: "plus.circle") }
            NavigationStack { SearchBooksView() }
                .tabItem { Label("Recherche", systemImage: "magnifyingglass") }
            NavigationStack { LoansView() }
                .tabItem { Label("Emprunts", systemImage: "book") }
            NavigationStack { ProfileView() }
                .tabItem { Label("Profil", systemImage: "person") }
        }
    }
}

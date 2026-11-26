import SwiftUI

struct AboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 65)).foregroundStyle(.blue)
            Text("BiblioSmart").font(.largeTitle.bold())
            Text("Mini-projet iOS SwiftUI de gestion de bibliothèque.")
                .multilineTextAlignment(.center)
            Text("Version 1.0 • Projet pédagogique")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle("À propos")
    }
}

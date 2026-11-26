# BiblioSmart — version complète (base de projet)

Projet iOS natif SwiftUI. Le ZIP contient les sources, `project.yml` pour XcodeGen,
et les étapes de configuration.

## Fonctionnalités présentes dans le code

- Écrans : connexion, inscription, accueil, ajout de livre, recherche API, détail/emprunt,
  liste des emprunts, profil, paramètres et à propos.
- Firebase Authentication : inscription email/mot de passe, connexion email/mot de passe,
  déconnexion et Google Sign-In.
- Cloud Firestore : création/liste des livres, favoris (service prêt), emprunts.
- API REST Open Library.
- Publicité Banner et Interstitial avec identifiants de test Google.
- Mode clair/sombre et préférence de langue (les traductions complètes restent à fournir).

**Important :** ce projet est un socle pédagogique prêt à configurer, pas une application déjà
connectée à TON compte Firebase. Il faut ajouter le fichier `GoogleService-Info.plist`, régler
l'URL Scheme Google, configurer les règles Firestore et compiler/tester sur le Mac. Les identifiants
de test publicitaires sont inclus; l'App ID de test est configuré dans `project.yml`.

## Prérequis

- Mac avec Xcode 16 ou plus récent recommandé.
- XcodeGen installé (ou création manuelle du projet Xcode).
- Connexion Internet pour Swift Package Manager, Firebase et Open Library.
- iOS cible 17.0.

## Étape 1 — Configurer Firebase

1. Aller sur https://console.firebase.google.com/ et créer un projet.
2. Ajouter une application iOS avec le Bundle ID exact : `com.student.BiblioSmart`.
3. Télécharger `GoogleService-Info.plist`.
4. Glisser le fichier dans Xcode, cocher la cible BiblioSmart et vérifier qu'il apparaît dans
   Build Phases > Copy Bundle Resources.
5. Dans Firebase Console > Authentication > Sign-in method, activer Email/Password et Google.
6. Dans Firestore Database, créer une base de données.
7. Pour Google, noter le `REVERSED_CLIENT_ID` dans `GoogleService-Info.plist`.

Ne partage jamais le fichier plist dans un dépôt public.

## Étape 2 — Générer le projet

Dans Terminal, se placer dans le dossier contenant `project.yml`, puis :
```bash
brew install xcodegen
xcodegen generate
open BiblioSmart.xcodeproj
```
Xcode va résoudre les packages Firebase, Google Sign-In et Google Mobile Ads.
Si tu ne peux pas installer XcodeGen, crée un projet iOS App SwiftUI dans Xcode puis ajoute
tous les fichiers du dossier `BiblioSmart` à la cible.

## Étape 3 — URL Scheme Google Sign-In

Dans Xcode :
1. Sélectionner le projet > Target BiblioSmart > Info.
2. Ouvrir URL Types > +.
3. Dans URL Schemes, coller la valeur `REVERSED_CLIENT_ID` du fichier Firebase.
4. Vérifier que le fournisseur Google est activé dans Firebase Authentication.

Documentation Google/Firebase :
https://firebase.google.com/docs/auth/ios/google-signin

## Étape 4 — Règles Firestore de départ

Les règles suivantes sont un exemple pédagogique à adapter. Elles exigent une authentification.
Ne les présente pas comme des règles de production : la collection books est ici accessible en lecture
à tous les utilisateurs connectés et l'écriture est réservée aux utilisateurs connectés.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /books/{bookId} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth != null;
    }
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

Pour une application réelle, ajoute des rôles (bibliothécaire/étudiant), des validations côté serveur
et des règles limitant qui peut créer/modifier les livres. L'écriture des emprunts doit aussi être
autorisée selon les règles de la faculté.

## Étape 5 — Google Mobile Ads

Le projet inclut :
- App ID de test : `ca-app-pub-3940256099942544~1458002511`
- Banner de test : `ca-app-pub-3940256099942544/2435281174`
- Interstitial de test : `ca-app-pub-3940256099942544/4411468910`

La bannière est placée dans l'écran d'accueil. Le gestionnaire interstitiel est inclus et précharge
l'annonce; pour déclencher l'interstitiel, appelle `InterstitialAdManager.show()` à un point de
transition naturel après avoir vérifié le flux utilisateur. Ne montre pas une publicité à chaque clic.

Documentation :
https://developers.google.com/admob/ios/quick-start
https://developers.google.com/admob/ios/banner
https://developers.google.com/admob/ios/interstitial

## Étape 6 — Tester

1. Lancer le simulateur iPhone depuis Xcode.
2. Créer un compte avec un email de test et un mot de passe de 6 caractères minimum.
3. Se déconnecter et tester la connexion.
4. Tester Google après configuration URL Scheme.
5. Ajouter un livre et vérifier la collection `books` dans Firestore.
6. Ouvrir le détail d'un livre et tester la demande d'emprunt.
7. Ouvrir Mes emprunts et vérifier le résultat.
8. Rechercher `Harry Potter` dans Recherche API.
9. Vérifier le mode sombre.
10. Vérifier que la bannière de test apparaît.

## Limites à connaître avant la soutenance

- La langue est sélectionnable, mais les chaînes de toute l'application ne sont pas encore traduites.
  Ajouter un catalogue `Localizable.xcstrings` français/anglais/arabe et les traductions.
- L'arabe nécessite aussi de vérifier le sens de lecture RTL.
- La collection favorites est prise en charge par `FirestoreService.saveFavorite`, mais il faut encore
  ajouter une interface complète pour gérer les favoris.
- L'interstitiel est implémenté dans le gestionnaire, mais son déclenchement UI doit être branché à un
  moment naturel du parcours et testé.
- Le formulaire d'emprunt enregistre une demande; il ne décrémente pas encore le stock et ne gère pas
  un retour transactionnel.
- Il faut compiler, corriger les éventuels avertissements/erreurs liés aux versions de SDK installées,
  puis tester sur le Mac de la faculté. Aucun ZIP ne peut contenir les secrets propres à ton projet Firebase.

## Architecture

- Models : Book, Loan
- Views : écrans SwiftUI
- Services : AuthService, FirestoreService, BookAPIService, GoogleAdsViews
- ViewModel : AuthViewModel
- Settings : AppStorage pour thème et préférence de langue

## Conseils de présentation

Présente les fonctionnalités réellement testées. Explique que Firebase gère l'authentification et
les données cloud, Open Library fournit les résultats de recherche, et SwiftUI construit les vues.
Ne prétends pas que les traductions ou les retours d'emprunt sont terminés tant qu'ils ne sont pas testés.

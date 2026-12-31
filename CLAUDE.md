# Sakura Music : notes de projet

Lecteur de musique iPhone hors ligne, surtout pour écouter ses propres productions (100 à 200 MP3 et WAV finis sur PC). Priorités : simplicité, couleurs personnalisables, rangement.

## Contraintes
- Budget 0 €. Pas de compte Apple Developer payant, pas de Mac. Prévenir avant toute étape qui pourrait coûter.
- Apple ID gratuit : aucun entitlement payant, ni CarPlay. Prévoir une réinstallation tous les 7 jours.
- Bundle ID `com.gurvandude.sakuramusic` : ne jamais le changer, les données en dépendent.
- Repo public : ni musique, ni identifiant, ni donnée perso. Commits avec l'adresse `noreply` de GitHub.
- Ne jamais demander les identifiants Apple.
- Cible : iPhone 16 Pro, iOS 27.2. Minimum iOS 17 (non testé en CI, faute de simulateur).

## Architecture
```
App/                 SwiftUI, PlayerModel (état partagé, session audio)
Packages/MusicCore/  sans interface, testé en CI : AudioEngine, puis file, tags, bibliothèque
UITests/             parcours dans le simulateur et captures
```
MusicCore n'importe jamais SwiftUI : une interface CarPlay pourra s'y brancher plus tard.

## Décisions
- **XcodeGen** : `project.yml` fait foi, le `.xcodeproj` n'est pas versionné.
- **Mode de langage Swift 5** : plus abordable pour débuter. Le code audio marque quand même ses closures `@Sendable` et revient sur le `MainActor`.
- **Runner `xcode-27`** (standard, gratuit en public) : seul à fournir iOS 27. S'il est saturé, lancer le workflow à la main avec `macos-26` (iOS 26.5). Jamais de `-large` ni `-xlarge`.
- **CI en trois jobs parallèles** (moteur, interface, `.ipa`) pour un retour rapide. N'installer que si les trois sont verts.
- **Tests audio en rendu hors ligne** : les échantillons sont vérifiés en mémoire, sans carte son.
- **Synchro PC (étape 5)** : script Python en lecture seule sur le Wi-Fi local, avec code d'appairage. Un fichier remplacé garde favoris et playlists ; une suppression demande confirmation.
- **Dossiers mis en avant**, titre = nom du fichier si les tags manquent.

## Conventions
- Textes de l'app, commentaires et commits en français. Identifiants de code en anglais.
- Après chaque push : vérifier le build et corriger avant de continuer.
- Ne jamais dire qu'une fonction marche sans test. Lister ce qui reste à vérifier sur l'iPhone.

## Avancement
- [ ] 1. Chaîne complète avec un son de test (validation sur l'iPhone attendue)
- [ ] 2. Bibliothèque, dossiers, import, tags, recherche
- [ ] 3. File d'attente, aléatoire, répétition, enchaînement sans coupure
- [ ] 4. Arrière-plan, écran verrouillé, appels, casque, Bluetooth
- [ ] 5. Synchro Wi-Fi avec le PC
- [ ] 6. Playlists, favoris, thèmes, écran de lecture, animations, icône
- V2 et V3 : après validation de la V1.

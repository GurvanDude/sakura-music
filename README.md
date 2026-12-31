# Sakura Music

Lecteur de musique iPhone natif, personnel et hors ligne. Swift, SwiftUI et AVAudioEngine, iOS 17 minimum.

**État : étape 1.** L'app joue un seul son de test, pour valider la chaîne GitHub Actions → `.ipa` → Sideloadly → iPhone.

## Installer sur l'iPhone depuis Windows

### Préparation (une seule fois)
1. Installe [Sideloadly](https://sideloadly.io), puis iTunes et iCloud **depuis le site d'Apple**. Les versions du Microsoft Store ne conviennent pas.
2. Branche l'iPhone en USB, déverrouille-le et touche **Se fier à cet ordinateur**.

### Installation
1. Sur GitHub : onglet **Actions**, dernier build vert, section **Artifacts**, télécharge `SakuraMusic-ipa` et décompresse-le. Il faut être connecté à GitHub.
2. Ouvre Sideloadly, dépose `SakuraMusic.ipa`, choisis ton iPhone et saisis ton Apple ID. Ne modifie pas le bundle ID dans les options avancées.
3. Clique sur **Start**.
4. Sur l'iPhone, active **Réglages → Confidentialité et sécurité → Mode développeur**, puis redémarre. L'option apparaît après une première installation.
5. Va dans **Réglages → Général → VPN et gestion de l'appareil**, touche ton Apple ID, puis **Faire confiance**.

## Réinstaller chaque semaine
Avec un Apple ID gratuit, l'app ne s'ouvre plus au bout de 7 jours. Refais les étapes 2 et 3 de l'installation.

Pour garder tes données :
- **ne supprime jamais l'app** de l'iPhone, installe par-dessus ;
- garde le **même Apple ID** et le **même bundle ID**.

L'écran affiche « Lancement n° X » : si le compteur continue après une réinstallation, les données sont conservées.

## Développement
Le projet Xcode est généré par [XcodeGen](https://github.com/yonaskolb/XcodeGen) depuis `project.yml`. À chaque push, GitHub Actions lance les tests dans un simulateur iOS 27.2, exporte des captures et crée le `.ipa`.

Aucun fichier audio n'est versionné : le son de test est généré par `scripts/make_test_tone.py`.

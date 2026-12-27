# Unqualifiable Demo

[Compiler et servir Flutter Web](docs/web.md)

La version 2.2.0+5 utilise le contrat français `/api/v2/clients`. Démarrer [demo-api 1.2.0](https://github.com/UnqualifiableDemo/demo-api/tree/v1.2.0) et recompiler Flutter. Conserver une origine sans chemin pour `API_BASE_URL`.

La V2 mobile gère les clients via demo-api. Le serveur conserve les données
en mémoire tant que son processus reste actif. Tirer la liste vers le bas
pour voir les modifications faites par un autre consommateur.

- [Configuration et compilation](docs/api-configuration.md)
- [Rapport d’intégration](docs/integration-api-v2.md)
- [Qualification iOS V2](docs/qualification-ios-v2.md)

## Développement

Flutter 3.50.1 et Dart 3.14.0 sur develop. Depuis la racine, exécuter
`flutter pub get --enforce-lockfile`, `flutter analyze` et `flutter test`.
L’exécution requiert API_BASE_URL à la compilation. Utiliser uniquement
des données fictives sur un réseau isolé.

La cible iOS utilise l’identifiant de bundle `fr.unqualifiable.demoMobile`. La signature est configurée localement pour le canal de distribution choisi. Les identifiants d’accessibilité sont l’interface des tests externes. L’application iOS doit être signée avant installation sur un appareil physique.

- [Spécifications V1](docs/specifications-v1.md)
- [Architecture](docs/architecture.md)
- [Design system de référence](docs/design-system.md)
- [Adaptations mobiles](docs/mobile-design-adaptations.md)
- [Contrat d’accessibilité iOS](docs/accessibility-contract.md)
- [Qualification sur iPhone physique](docs/qualification-ios-v1.md)
- [Bilan de développement](docs/development-v1.md)

## Compatibilité V2

L’ancienne [build 2.0.0+4](docs/release-v2.md) utilise [demo-api 1.0.0](https://github.com/UnqualifiableDemo/demo-api). Installer d’abord le serveur avec Python 3.14.6 et uv en suivant son README. Pour un iPhone, prévoir macOS, Xcode, une signature valide et un réseau privé commun. Le [guide iOS](docs/api-configuration.md) détaille les commandes de démarrage et de compilation.

Le code est sous [licence MIT](LICENSE). Les fichiers de la police Jost sont distribués sous [SIL OFL 1.1](assets/fonts/OFL.txt).

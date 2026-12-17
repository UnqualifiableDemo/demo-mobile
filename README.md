# Unqualifiable Demo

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

[Notes candidates et dépendances](docs/release-v2.md) pour demo-mobile 2.0.0+4, demo-api 1.0.0 et demo-automation 2.0.0.

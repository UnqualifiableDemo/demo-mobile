# Unqualifiable Demo

Application Flutter iOS et Web de gestion de clients, conçue pour les démonstrations Appium et Robot Framework. La V1 propose un formulaire de création et de modification, une liste de clients et une suppression après glissement et confirmation. Les données résident en mémoire et sont réinitialisées au démarrage d’un nouveau processus.

## Développement

Utiliser Flutter **3.50.1**, Dart **3.14.0** et la branche `develop`.

```sh
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web
flutter build ios --release --no-codesign
```

La cible iOS utilise l’identifiant de bundle `fr.unqualifiable.demoMobile`. La signature est configurée localement pour le canal de distribution choisi. Les identifiants d’accessibilité sont l’interface des tests externes. L’application iOS doit être signée avant installation sur un appareil physique.

- [Spécifications V1](docs/specifications-v1.md)
- [Architecture](docs/architecture.md)
- [Design system de référence](docs/design-system.md)
- [Adaptations mobiles](docs/mobile-design-adaptations.md)
- [Contrat d’accessibilité](docs/accessibility-contract.md)
- [Bilan de développement](docs/development-v1.md)

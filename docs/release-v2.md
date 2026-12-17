# demo-mobile v2.0.0 — notes proposées

La build iOS 2.0.0+4 relie Flutter à [demo-api 1.0.0](https://github.com/UnqualifiableDemo/demo-api). Les clients restent disponibles après fermeture de l’application tant que le serveur fonctionne. Tirer la liste vers le bas actualise les données, même depuis une liste vide.

Les formulaires préviennent les doubles soumissions et distinguent conflits métier et pannes réseau. La présentation conserve le design system. Les identifiants d’accessibilité des cartes reprennent l’UUID du serveur pour les parcours [demo-automation 2.0.0](https://github.com/UnqualifiableDemo/demo-automation).

Utiliser Flutter 3.50.1, Dart 3.14.0 et le [guide de compilation et de signature](api-configuration.md). Fournir API_BASE_URL à la compilation et réserver le HTTP à un réseau privé isolé. Le JDD nominal est Anne Aumaly. Le [rapport iOS](qualification-ios-v2.md) distingue les observations originales des extraits de démonstration adaptés.

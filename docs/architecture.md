# Architecture mobile V2

DemoApp reçoit ClientRepository. main injecte exclusivement ApiClientRepository.
Les widgets ne construisent aucune URL. Le dépôt adapte les modèles au JSON
et vérifie les UUID. ApiClient centralise le transport, les en-têtes, le
délai, le décodage et la traduction des erreurs. InMemoryClientRepository
reste disponible pour les tests. Le serveur V2 utilise sa propre mémoire.

```text
lib/
  presentation/   Écrans et état
  domain/         Modèles et interfaces de Repository
  data/           Implémentations et adaptateurs REST
test/             Tests Flutter
```

Voir [la configuration](api-configuration.md) et [le rapport](integration-api-v2.md).

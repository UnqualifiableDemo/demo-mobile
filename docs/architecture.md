# Architecture cible

La présentation Flutter gère les écrans et leur état. Le domaine contiendra les modèles et les contrats de Repository. La couche données implémentera ces contrats et adaptera les réponses de la future API REST.

Un Repository expose des opérations métier et renvoie des modèles du domaine. Le code de présentation reçoit l’interface par injection de dépendances. Il pourra utiliser une implémentation de test sans dépendre de HTTP ni du stockage. L’implémentation distante convertira les réponses API et mappe ses erreurs vers les erreurs du domaine.

```text
lib/
  presentation/   Écrans et état
  domain/         Modèles et interfaces de Repository
  data/           Implémentations et adaptateurs REST
test/             Tests Flutter
```

L’application communiquera avec la future API via HTTPS et un contrat OpenAPI versionné. L’API assurera l’accès aux données PostgreSQL. L’URL de l’API sera fournie par configuration de build, par exemple via `--dart-define`. Les valeurs embarquées dans la build doivent être publiques. La signature iOS et les réglages locaux resteront sur la machine ou dans le système de distribution.

L’automatisation interagira avec l’application déployée via Appium. L’identifiant de bundle et les identifiants d’accessibilité constituent l’interface de test mobile.

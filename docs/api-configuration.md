# Configuration de la V2 sur iPhone

Utiliser Flutter 3.50.1 et Dart 3.14.0. Sur l’iMac, choisir l’IPv4 de
l’interface reliée au même réseau privé que le téléphone. Adapter en0 si
nécessaire. Dans le terminal du serveur, depuis le dépôt demo-api, lancer

```sh
export API_HOST="$(ipconfig getifaddr en0)"
test -n "$API_HOST" && scripts/api demo
```

Le serveur écoute sur cette seule adresse. Arrêter avec Ctrl+C. La mémoire
est partagée entre les consommateurs du même processus et disparaît à son
arrêt. Le mode local du serveur sur 127.0.0.1 est réservé au Mac. Sur
l’iPhone, localhost désigne le téléphone. Ne pas utiliser 0.0.0.0 comme
destination. Le serveur HTTP sans authentification doit rester sur un
réseau privé isolé avec données fictives, sans redirection Internet.

Dans un autre terminal, depuis demo-mobile, renseigner DEVICE_ID localement
et vérifier l’adresse avant la compilation.

```sh
export API_HOST="$(ipconfig getifaddr en0)"
export API_BASE_URL="http://${API_HOST:?IPv4 requise}:8000"
curl -fsS "$API_BASE_URL/health"
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build ios --release --dart-define="API_BASE_URL=$API_BASE_URL"
```

L’origine doit commencer par http:// ou https://, sans chemin métier,
identifiants, paramètres ni fragment. L’application ajoute /api/v1.
Une configuration absente ou incorrecte produit un diagnostic. Une adresse
qui change nécessite une nouvelle compilation. Ne pas versionner la valeur.

## Signature et installation

Pour isoler la signature comme lors de la qualification, utiliser une copie
temporaire des sources sans fichiers Xcode locaux. Depuis cette copie,
après résolution verrouillée, fournir TEAM_ID et DERIVED_DATA localement.

```sh
flutter build ios --release --config-only --no-codesign --no-pub \
  --dart-define="API_BASE_URL=$API_BASE_URL"
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "${DERIVED_DATA:?}" \
  DEVELOPMENT_TEAM="${TEAM_ID:?}" build
APP="$DERIVED_DATA/Build/Products/Release-iphoneos/Runner.app"
codesign --verify --deep --strict "$APP"
```

La commande de configuration prépare la compilation. Xcode effectue ensuite
la compilation et la signature. Vérifier le profil et l’appareil cible.
Après accord explicite de remplacement uniquement, installer puis lancer

```sh
xcrun devicectl device install app --device "${DEVICE_ID:?}" "$APP"
xcrun devicectl device process launch --device "$DEVICE_ID" fr.unqualifiable.demoMobile
```

Pour un lancement Flutter direct après accord, utiliser
`flutter run --release -d "$DEVICE_ID" --dart-define="API_BASE_URL=$API_BASE_URL"`.
Pour revenir à la V1, extraire `git archive v1.0.0` dans une autre copie,
résoudre son verrou et reprendre la procédure Xcode avec un autre répertoire
de compilation, sans dart-define. Revalider la date du profil avant installation.
Les deux versions utilisent le même bundle et se remplacent.

## Autorisations

La réponse de Safari confirme le trajet réseau. Dans l’application, accepter
la demande d’accès au réseau local, expliquée par NSLocalNetworkUsageDescription.
En cas de refus, vérifier les réglages de confidentialité de l’application et
réessayer. Vérifier aussi le serveur, l’interface et le pare-feu. Aucune
désactivation ATS globale, aucune exception ajoutée. Contrôler le transport
réel sur l’appareil avant de décider d’une éventuelle exception ciblée.

Références Apple sur [la confidentialité du réseau local](https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy)
et [ATS pour les ressources locales](https://developer.apple.com/documentation/bundleresources/information-property-list/nsapptransportsecurity/nsallowslocalnetworking).

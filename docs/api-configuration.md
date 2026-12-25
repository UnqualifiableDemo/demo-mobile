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
identifiants, paramètres ni fragment. L’application 2.2.0 ajoute `/api/v2` avec demo-api 1.2.0.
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

## Version et renouvellement des builds signées

La version mobile suit le jalon fonctionnel majeur. Dans pubspec.yaml,
`2.2.0+5` donne CFBundleShortVersionString 2.2.0 et CFBundleVersion 5.
Le compteur augmente à chaque nouvelle build destinée à la distribution
(V1 1.0.0+2). La version publiée 2.0.0+4 utilise `/api/v1`. La version mobile ne crée
aucun tag ni aucune publication.

Les profils des deux applications contrôlés le 17 décembre 2026 expirent
le **22 décembre 2026 à 03:29:13 UTC**. Conserver les sources et les verrous.
Une ancienne application signée ne garantit plus le retour arrière après
expiration.

1. Avant tout renouvellement, obtenir l’autorisation du titulaire de
   l’équipe Apple. Dans Xcode, contrôler l’équipe, l’appareil, le bundle
   et la validité de l’identité de développement avec sa clé privée.
   Ne pas révoquer ou remplacer les certificats existants.
2. En signature automatique, depuis une copie isolée, ouvrir
   ios/Runner.xcworkspace, choisir Runner, Signing & Capabilities, l’équipe
   déjà qualifiée et l’iPhone. Avec l’accord du titulaire, laisser Xcode
   demander un profil valide lors de la compilation. En gestion manuelle,
   le titulaire régénère le profil de développement pour le même App ID,
   le certificat valide et l’appareil, puis télécharge et installe ce profil.
   Si le certificat a expiré, traiter son renouvellement séparément avec
   le titulaire. Voir la [procédure Apple](https://developer.apple.com/help/account/provisioning-profiles/edit-download-or-delete-profiles/).
3. Dans deux répertoires neufs, extraire respectivement le tag v1.0.0 et
   le commit mobile V2 qualifié avec git archive. Ne pas utiliser DEMO-v1
   pour compiler. Reprendre la procédure de signature ci-dessus, avec deux
   chemins DERIVED_DATA distincts et API_BASE_URL uniquement pour la V2.
4. Vérifier la signature, le bundle et les deux numéros de version. Pour
   chaque build, lire uniquement la date avec la commande ci-dessous et
   vérifier localement que l’appareil figure dans ProvisionedDevices.
   Ne pas publier le profil. Si nécessaire, contrôler séparément la
   signature de WebDriverAgent avant de reprendre les tests physiques.

```sh
security cms -D -i "$APP/embedded.mobileprovision" | plutil -extract ExpirationDate raw -
codesign --verify --deep --strict "$APP"
plutil -extract CFBundleShortVersionString raw "$APP/Info.plist"
plutil -extract CFBundleVersion raw "$APP/Info.plist"
```

Après renouvellement, réinstaller uniquement la version voulue avec accord,
vérifier le lancement hors débogueur et rejouer les contrôles de la version.

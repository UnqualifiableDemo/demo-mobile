# Lancer Flutter Web en local

La même application Flutter utilise le contrat français sur iOS et sur le Web.
Pour le Web, prévoir Flutter 3.50.1, Dart 3.14.0, les dépendances du verrou
déjà en cache, le SDK Web, Python 3.14.6 et demo-api installé. Utiliser
uniquement des données fictives. Vérifier que les ports 8000 et 8080 sont
libres et conserver les deux terminaux ouverts.

## 1. Démarrer demo-api

Depuis la racine de demo-api, lancer le serveur en mémoire.

```sh
API_HOST=127.0.0.1 API_PORT=8000 \
  API_WEB_ORIGIN=http://127.0.0.1:8080 scripts/api local
```

## 2. Construire et servir demo-mobile

Depuis la racine de demo-mobile, vérifier l’API avant la compilation.

```sh
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/api/v2/clients
flutter pub get --offline --enforce-lockfile
flutter build web --no-pub --no-web-resources-cdn \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Ouvrir [Mes clients](http://127.0.0.1:8080) dans Chromium. Vérifier le compteur
ou le message de liste vide. Le serveur statique fournit aussi CanvasKit et
les polices Jost. Le dossier généré build/web est exclu de Git.

API_BASE_URL est l’origine de l’API sans chemin. API_WEB_ORIGIN correspond
exactement à l’origine du navigateur, sans barre finale. Ne pas remplacer
127.0.0.1 par localhost dans le navigateur. En cas de port occupé, choisir
un autre port libre et reporter le changement dans toutes les commandes
concernées, sans interrompre un autre service.

Après modification des sources ou de l’origine API, arrêter le serveur Web,
reconstruire puis relancer et recharger la page. Pour modifier l’origine
Web autorisée, redémarrer l’API. Ctrl+C dans chaque terminal arrête les
serveurs. L’arrêt de l’API efface toutes les fiches en mémoire.

## Utilisation

Le bouton RAFRAÎCHIR relit la liste après un changement externe, même à vide.
Le crayon ouvre la modification et la corbeille demande confirmation.
Utiliser Tab pour parcourir les commandes et Entrée pour les activer.
Sur une fenêtre basse, faire défiler le formulaire pour accéder aux préférences.
Voir le [contrat d’accessibilité](accessibility-contract.md).

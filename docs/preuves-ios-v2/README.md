# Qualification finale — 17 décembre 2026

> Les noms et courriels fictifs ont été harmonisés après les essais. Les captures originales conservent les anciennes valeurs. Les traces textuelles adaptées ne constituent pas une nouvelle exécution.

Les captures PNG du dossier build4 ont été obtenues via WebDriverAgent
sur iPhone 14 Pro. Les preuves relient [écrans et actions](../qualification-ios-v2.md),
[extraits de l’arbre XCUITest](build4/xcuitest.json), [traces serveur UTC](build4/http.txt),
[lectures et écritures de contrôle](build4/api.ndjson) et [empreintes des trois builds](build4/builds.json).
Le fichier ancienne-piste-build3.png est le seul comparatif de la build 3
dans ce sous-dossier. Les noms d’état correspondent aux clés du relevé
XCUITest. Les attributs sont limités aux identifiants, libellés, valeurs,
types, états de visibilité et activation. Données fictives exclusivement.

Le collecteur temporaire enregistre les réponses effectivement traitées.
Les tentatives hors ligne sans réponse HTTP n’y figurent pas. Le 500 à
05:05:26 UTC est volontaire. Les profils, signatures complètes et captures
de demandes de code sont exclus.

## Essais préliminaires sur la build 3 — 16 décembre 2026

Les captures proviennent de devicectl sur l’appareil physique. Horaires de la
barre d’état en heure de Paris. Les [événements HTTP](http.txt) sont en UTC.
Un observateur éphémère autour de l’application ASGI relève la famille du
client HTTP, la méthode, le motif de route et le statut. Le préfixe du
routeur est /api/v1. Aucun changement de contrat, de stockage ou de code API.
Les événements Dart correspondent aux lancements contrôlés de la V2.
Le fichier [api.ndjson](api.ndjson) contient les observations du client de
contrôle sur le Mac, dans l’ordre méthode, id, statut et corps.
[Les empreintes](builds.json) identifient les exécutables Dart signés.

- [Après fermeture et relance](persistance.png) — le client créé via POST
  est affiché avec son téléphone et ses préférences.
- [API arrêtée](indisponible.png) — erreur explicite et commande de reprise.
- [Chargement](chargement.png) — serveur dédié brièvement suspendu pendant
  le lancement pour rendre l’attente observable.
- [Réponse après redémarrage](reprise.png) — compteur zéro et message de liste vide.

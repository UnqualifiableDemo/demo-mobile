# Preuves iPhone 14 Pro — 16 décembre 2026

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

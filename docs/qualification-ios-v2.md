# Qualification physique iOS V2 — 17 décembre 2026

> Rectification documentaire. Les observations ci-dessous reprennent les identités originales du commit `6b07044`. Les fichiers JSON et NDJSON de la copie courante ont été adaptés ensuite pour la démonstration Anne Aumaly. Ils ne constituent pas un nouveau passage sur iPhone.

**GO technique pour l’automatisation V2, après validation du rapport.**
Les huit parcours ont été exécutés sur iPhone 14 Pro, iOS 27.2.1, avec
la build Release signée 2.0.0+4. Aucun scénario Robot Framework lancé.

## Conditions et méthode

La V1 1.0.0+2 a été reconstruite depuis v1.0.0, indépendamment de DEMO-v1.
Le 16 décembre, la build 3 a remplacé la V1 après autorisation. Le 17,
la correction visuelle a donné la build 4. Avant installation, codesign
--verify --deep --strict a réussi, l’App ID et la présence de l’iPhone dans
les profils ont été contrôlés. Les profils V1 et V2 expirent le 22 décembre
2026 à 03:29:13 UTC. devicectl confirme Unqualifiable Demo 2.0.0, build 4.
La [reconstruction et le renouvellement](api-configuration.md) sont documentés.
Aucune réinstallation V1 effectuée.

L’API dédiée écoutait sur l’interface privée de l’iMac, en mémoire avec un
seul processus. Safari a reçu le statut ok selon le retour utilisateur.
L’accès local de Flutter est confirmé séparément par les échanges Dart,
les données et l’écran. La boîte d’autorisation réseau initiale n’a pas
été observée directement. Aucun réglage ATS, pare-feu, routeur ou compte
Apple modifié. Utiliser uniquement des données fictives sur réseau isolé.

La première tentative du 16 décembre a expiré pendant l’activation de
XCTest (XCTFuture 1000). La saisie du code sur l’appareil au démarrage
suivant a permis à WebDriverAgent de démarrer. Les parcours utilisent
XCUITest via WebDriverAgent et relais USB, avec des appels de contrôle
HTTP indépendants. Les [preuves finales](preuves-ios-v2/README.md)
sont séparées des essais préliminaires.

## 1. Création Flutter — réussi

- **Préconditions et actions.** Liste vide. Contrôle du formulaire vide,
  puis saisie de Camille Martin, Mme., camille.ios@example.org, 0612345678,
  Paris, professionnel, e-mail activé et SMS désactivé. Double appui sur
  Enregistrer pendant que le serveur était brièvement suspendu.
- **Attendu.** Un seul POST, confirmation après le 201, compteur à un,
  dix propriétés identiques à la lecture, dont un UUID v4 serveur.
- **Observé.** Un POST 201 à 05:03:44 UTC. L’arbre montre client_saving
  et les deux actions désactivées. Confirmation « Client enregistré ».
  GET liste et GET individuel concordent, téléphone et booléens compris.
  UUID 6065edeb-4746-4cc9-9333-d438ff39c72b.
- **Anomalie et correction.** Piste turquoise par défaut sur la build 3.
  Thème des indicateurs fixé à Palette.divider et Palette.gold. Double
  appui rejoué sur la build 4. [Avant](preuves-ios-v2/build4/ancienne-piste-build3.png),
  [après](preuves-ios-v2/build4/saving.png), [confirmation](preuves-ios-v2/build4/created.png).

## 2. Création API et actualisation — réussi

- **Préconditions et actions.** Camille Martin déjà affichée, POST d’Ada Martin
  via HTTP puis geste vers le bas. Après réinitialisation du serveur,
  nouvelle création depuis une liste vide et même geste.
- **Attendu.** Carte ajoutée, ordre serveur, zéro initial conservé et
  compteur incrémenté dans les deux cas.
- **Observé.** POST 201, puis GET Dart 200. Deux fiches dans l’ordre
  Camille (Flutter) puis Ada (API), UUID 801ca51b-b137-4bfc-8b0d-5b9531088026 pour Ada.
  Après réinitialisation, passage de zéro à un, UUID distinct.
  [Liste peuplée](preuves-ios-v2/build4/two.png) et
  [départ à vide](preuves-ios-v2/build4/fromEmpty.png).
- **Anomalie et correction.** Aucune.

## 3. Modification Flutter — réussi

- **Préconditions et actions.** Deux clients. Lecture individuelle de
  Camille, appui sur le crayon, remplacement de Paris par Lyon et validation.
- **Attendu.** PUT 200, confirmation et UUID conservé.
- **Observé.** « Client modifié ». Les deux GET encadrant le PUT montrent
  que seule city a changé. [Confirmation](preuves-ios-v2/build4/updated.png).
- **Anomalie et correction.** Aucune. Contrôle complémentaire sur un autre
  client supprimé via API pendant l’édition. PUT 404, message
  [client indisponible](preuves-ios-v2/build4/missing.png), retour à la
  liste actualisée sans recréation.

## 4. Suppression Flutter — réussi

- **Préconditions et actions.** Deux fiches. Glissement vers la droite,
  annulation, GET de contrôle, glissement vers la gauche, confirmation.
- **Attendu.** Annulation sans effet, puis DELETE 204, retrait de Camille,
  compteur à un et GET individuel 404.
- **Observé.** Deux fiches après annulation. Action delete_client suivie
  du même UUID dans les deux sens. client_deleting visible pendant l’attente.
  Une suppression 204, compteur à un, confirmation et 404 CLIENT_NOT_FOUND.
  [Dialogue](preuves-ios-v2/build4/dialog.png), [pendant](preuves-ios-v2/build4/deleting.png),
  [résultat](preuves-ios-v2/build4/deleted.png).
- **Anomalie et correction.** Même piste que le parcours 1, corrigée dans
  le thème et vérifiée à nouveau pendant le DELETE de la build 4.

## 5. Unicité — réussi

Contrôle croisé au commit `6b07044`, dans `docs/preuves-ios-v2/build4/`.
Le POST 201 de `api.ndjson` contient l’adresse en minuscules. Le champ saisi dans
`xcuitest.json` contient la même adresse en majuscules. Le [journal HTTP](preuves-ios-v2/build4/http.txt)
confirme le POST Dart 409 à 05:04:16 UTC le 17 décembre 2026. Ce journal seul
ne contient pas le corps envoyé. Les deux valeurs concordent après conversion
en minuscules. La cliente de ce contrôle est celle créée par API.

- **Préconditions et actions.** Ada créée par API. Tentative de création
  d’Alex Test avec IOS-V2-ADA@example.org au lieu de ios-v2-ada@example.org.
- **Attendu.** Conflit, saisie intacte et aucun doublon.
- **Observé.** POST 409. « Cette adresse e-mail est déjà utilisée. »
  sous le champ. Nom, prénom et adresse conservés. GET de la collection
  entière limité à l’unique fiche initiale. [Formulaire](preuves-ios-v2/build4/conflict.png).
- **Anomalie et correction.** Aucune.

## 6. Durée de vie des données — réussi

- **Préconditions et actions.** Ada seule. Arrêt complet de Flutter via
  WebDriverAgent, état processus 1, relance, puis arrêt et redémarrage
  du serveur seul, sans DELETE. Actualisation par geste.
- **Attendu.** Même client après relance mobile, aucun après relance API.
- **Observé.** Même UUID et compteur à un après relance. GET externe [],
  GET Dart 200, compteur zéro et message de liste vide après le geste.
  [Après relance mobile](preuves-ios-v2/build4/reopened.png),
  [après relance API](preuves-ios-v2/build4/reset.png).
- **Anomalie et correction.** Aucune.

## 7. Panne et reprise — réussi

- **Préconditions et actions.** Édition d’une fiche avec Tours. Arrêt de
  l’API avant enregistrement, retour à la liste, injection temporaire d’une
  défaillance du dépôt sur l’instance dédiée pour produire un 500, puis
  retour au serveur normal et appui sur Réessayer. Suspension contrôlée
  pour observer l’attente puis dépasser dix secondes.
- **Attendu.** Pas de faux succès ou de faux état vide. Distinguer panne
  réseau, erreur interne et délai. Reprendre sans réinstallation.
- **Observé.** Saisie conservée, bouton VÉRIFIER. Erreur de consultation,
  puis message serveur 500. Après reprise, indicateur, GET 200 et liste
  vide sans relancer Flutter. Le délai a été identifié en lecture et en
  écriture. Appuyer sur VÉRIFIER a provoqué un GET individuel sans
  répétition du PUT. La ville sur le serveur était restée Paris.
  [Écriture hors ligne](preuves-ios-v2/build4/offlineWrite.png),
  [réessai](preuves-ios-v2/build4/offlineRead.png),
  [500](preuves-ios-v2/build4/server.png), [attente](preuves-ios-v2/build4/loading.png),
  [délai](preuves-ios-v2/build4/timeout.png), [reprise](preuves-ios-v2/build4/recovered.png).
- **Anomalie et correction.** Aucune défaillance applicative. L’incident
  volontaire a été retiré sans changement de code ni de contrat API.

## 8. Accessibilité et présentation — réussi

- **Préconditions et actions.** Session WebDriverAgent active. Relevés
  sur liste, saisie, erreurs, menu, gestes, confirmations et états réseau.
- **Attendu.** Identifiants V1 conservés, UUID entiers et états
  significatifs repérables. Respect du design system mobile.
- **Observé.** 45 identifiants ou motifs distincts dans l’arbre après
  normalisation des UUID. 44 visibles au moins une fois. customer_type_error
  présent hors zone visible dans le relevé à vide. Les cinq motifs de
  carte portent l’UUID intégral. Bandeau sombre, filet or, boutons,
  cartes, dialogue et hiérarchie conformes sur les captures contrôlées.
  Jost vérifiée par le test du thème, sans identification optique de police.
  [Contrat et limites](accessibility-contract.md) et
  [extraits XCUITest](preuves-ios-v2/build4/xcuitest.json).
- **Anomalie et correction.** Blocage d’accès XCTest levé sur l’appareil.
  La correction de piste a été vérifiée sur les deux écritures concernées.
  Il s’agit d’une qualification des identifiants et d’une revue visuelle,
  pas d’un audit VoiceOver complet.

## Clôture

Dernier témoin supprimé, [écran vide](preuves-ios-v2/build4/clean.png)
et GET [] confirmés. Session fermée, serveur, runner et relais arrêtés.
La build 4 reste installée. Les tests Flutter (23/23) et l’analyse sans
anomalie ont été rejoués après correction. Le passage à l’automatisation
reste soumis à validation explicite du jalon.

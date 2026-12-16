# Qualification iOS V2 — 16 décembre 2026

**NO GO provisoire pour l’automatisation.** L’application 2.0.0+3 est
installée et la communication Flutter avec FastAPI est établie. Les huit
parcours ne sont pas encore validés intégralement.

## Installation et environnement

- iPhone 14 Pro physique, iOS 27.2.1, Xcode 27.2. Safari a affiché
  `{"status":"ok"}` selon le retour utilisateur. Le Mac avait reçu 200.
- V1 1.0.0+2 reconstruite depuis v1.0.0, V2 reconstruite après le changement
  de version. Les deux signatures ont passé codesign --verify --deep --strict.
  Les profils incluent l’appareil et expirent le 22 décembre 2026 à
  03:29:13 UTC. La réinstallation de la V1 n’a pas été effectuée.
  Voir [renouvellement et reconstruction](api-configuration.md).
- Après accord, installation et lancement par devicectl. L’inventaire
  confirme fr.unqualifiable.demoMobile 2.0.0, build 3. L’accès local
  effectif est démontré par les requêtes Dart et les données de l’écran.
  L’interaction avec la boîte d’autorisation réseau n’a pas été observée.
- Instance FastAPI dédiée sur l’interface privée de l’iMac. Le pare-feu était
  déjà désactivé à l’audit. Aucun réglage réseau, iOS ou Apple modifié.
  Données fictives uniquement. [Dossier de preuves](preuves-ios-v2/README.md).

## Incident commun et tentatives de correction

Le relais USB sur le Mac ne reçoit pas de réponse du runner sur le port 8100.
Deux essais xcodebuild dont un sans recompilation puis deux essais Product →
Test dans Xcode, sur une copie de WebDriverAgent, ont échoué après environ
60 secondes. La console indique `XCTFuture Code=1000: Timed out while enabling
automation mode.` L’écran de l’iPhone demande la saisie du code pour XCTest.
Cette action personnelle reste requise. Aucun contournement. Les captures
du seul écran de démonstration via devicectl et un relevé HTTP temporaire
ont permis des contrôles indépendants. Aucun correctif applicatif justifié
par ces observations. Les gestes et les assertions d’accessibilité restent
à rejouer une fois XCTest autorisé.

## Résultats par parcours

### 1. Création Flutter — bloqué

- Préconditions et actions réalisées. Lancement de la V2, API vide et
  GET Dart 200. La saisie du formulaire n’a pas pu être pilotée.
- Attendu. Un seul POST malgré un double appui, indicateur, confirmation,
  compteur à un, comparaison des dix propriétés via GET.
- Observation et suite. Aucune création mobile attestée. Rejouer après
  résolution de l’incident XCTest, y compris les deux préférences.

### 2. Création API — partiel

- Préconditions et actions réalisées. Liste vide, POST du témoin Ada Martin
  puis relance du processus Flutter.
- Attendu. Actualiser par geste depuis une liste vide puis peuplée, vérifier
  l’ordre, la carte, le compteur et les valeurs.
- Observation et suite. POST 201, UUID d4e685ce-9e1c-4905-a263-7deb952c7ef4.
  La [carte](preuves-ios-v2/persistance.png) montre un client, le téléphone
  0123456789, Paris, le type particulier et les préférences oui/non.
  La relance ne démontre pas le pull-to-refresh. Rejouer les deux gestes.

### 3. Modification Flutter — bloqué

- Préconditions et actions réalisées. Client témoin affiché, crayon visible.
- Attendu. Ouvrir la fiche, modifier la ville, vérifier PUT 200, confirmation
  et conservation de l’UUID par GET.
- Observation et suite. Aucune interaction d’édition physique validée.
  Reprendre au crayon après déblocage XCTest.

### 4. Suppression Flutter — bloqué

- Préconditions et actions réalisées. Carte présente avant arrêt serveur.
- Attendu. Glissement dans les deux sens, annulation puis confirmation,
  DELETE 204, compteur ajusté, disparition et GET 404.
- Observation et suite. La perte du témoin au redémarrage ne prouve aucune
  suppression mobile. Rejouer intégralement après déblocage XCTest.

### 5. Unicité — bloqué

- Préconditions et actions réalisées. Adresse fictive créée côté serveur.
- Attendu. Soumission Flutter avec autre casse, 409 EMAIL_ALREADY_EXISTS,
  erreur sous l’e-mail, saisie conservée et un seul résultat par filtre.
- Observation et suite. Le conflit est couvert par tests développeur,
  aucune soumission physique constatée. Rejouer via le formulaire.

### 6. Persistance — partiel

- Préconditions et actions réalisées. Création du témoin, fermeture complète
  et relance par devicectl avec --terminate-existing, GET par UUID, arrêt
  du processus API puis démarrage d’une nouvelle instance.
- Attendu. Conservation après relance mobile et disparition après relance
  serveur suivie d’une actualisation.
- Observation et suite. Même UUID et fiche intacte après relance mobile.
  Sans DELETE, l’API retourne ensuite [] et la [liste](preuves-ios-v2/reprise.png)
  affiche zéro après rechargement au lancement. Les deux durées de vie
  sont confirmées. Reste à observer le geste sans relancer Flutter.

### 7. Indisponibilité — partiel

- Préconditions et actions réalisées. API arrêtée, lancement mobile,
  redémarrage API, suspension brève du serveur de test au lancement
  suivant pour rendre visible l’attente, puis reprise.
- Attendu. Distinguer erreur, chargement et liste vide. Reprise via le
  bouton sans réinstallation, aucune confirmation de succès erronée.
- Observation et suite. [Erreur réseau](preuves-ios-v2/indisponible.png)
  avec RÉESSAYER LE CHARGEMENT et aucun faux succès. [Indicateur](preuves-ios-v2/chargement.png)
  puis GET Dart 200 et liste vide sans réinstallation. Vérifier encore
  l’appui sur Réessayer et une écriture hors ligne après déblocage.

### 8. Accessibilité et design — bloqué pour XCUITest

- Préconditions et actions réalisées. Runner signé, iPhone ciblé, relais
  local lancé. Comparaison visuelle des captures avec le design V1.
- Attendu. Lire les identifiants du [contrat](accessibility-contract.md)
  dans l’arbre, identifier la carte et ses actions par UUID, vérifier
  les messages et indicateurs, l’enregistrement et la suppression.
- Observation et suite. Bandeau sombre, filet or, bouton rectangulaire,
  carte et hiérarchie conformes sur les écrans observés. Police exacte,
  formulaire et gestes non vérifiés physiquement. L’expiration de la
  demande de code empêche toute conclusion sur l’arbre XCUITest.
  Saisir le code uniquement sur l’iPhone lors du prochain Product → Test.

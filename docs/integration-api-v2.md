# Intégration Flutter et API REST — 17 décembre 2026

**GO technique pour l’automatisation V2, sous réserve de validation du jalon.**
La version 2.0.0+4 signée est installée sur l’iPhone 14 Pro. Les huit
parcours physiques ont réussi après correction de la piste des indicateurs.
Voir le [rapport par parcours](qualification-ios-v2.md) et les [preuves](preuves-ios-v2/README.md).

## État de départ et préservation

Les trois dépôts sont sur develop. Les deux branches distantes develop
correspondent aux commits locaux, sans commit en avance à l’audit.

- demo-mobile, e77df4d. project.pbxproj contient une évolution du format
  et l’équipe de signature locale. Runner.xcscheme contient une nouvelle
  version de schéma, un lancement Release et le réglage de validation Metal.
  Ces fichiers restent hors du commit. Les compilations ont utilisé des
  copies isolées et la signature fournie à Xcode en ligne de commande.
- demo-automation, 695fa2e. Modifications existantes de
  resources/mobile/clients.resource (gestes et suppression),
  variables/mobile/configuration.resource (configuration locale de l’appareil
  et Appium) et variables/mobile/locators.resource (dialogue). Fichiers
  non suivis docs/release-v1.md et tests/mobile/suppression_client.robot.
  Aucune modification apportée.
- demo-api, 0826061, dépôt local propre sans distant. Aucun changement de contrat.
- Les tags GitHub v1.0.0 concordent avec les références locales. Les copies
  DEMO-v1 sont propres et détachées sur 3d1d29f et 9b5cb85. SDK et cache
  du POC copiés temporairement pour ne pas y écrire.

## Architecture, données et erreurs

Le point d’entrée utilise exclusivement ApiClientRepository. Le dépôt en
mémoire reste pour les tests. [http 1.6.0](https://pub.dev/packages/http/versions/1.6.0)
supporte le SDK Dart 3.14.0, offre une interface injectable et MockClient.
Le verrou ajoute aussi http_parser 4.1.2, typed_data 1.4.0 et web 1.1.2.
Le client centralise les en-têtes JSON, UTF-8 et l’origine API_BASE_URL.
Une future authentification pourra compléter les en-têtes dans ApiClient.request.
Aucun jeton ni compte introduit.

| Opération sous /api/v1 | Statut | Comportement |
|---|---|---|
| GET /clients | 200 | Ordre serveur et compteur calculé sur la liste |
| GET /clients/{id} | 200 ou 404 | Lecture par UUID ou absence |
| POST /clients | 201 | Utilisation du client renvoyé |
| PUT /clients/{id} | 200 | Remplacement complet et contrôle du même UUID |
| DELETE /clients/{id} | 204 | Aucun décodage, puis actualisation |

Les neuf champs modifiables sont civility (male, female), lastname,
firstname, email, phone et city (chaînes facultatives, vide normalisé à
null), customerType (individual, professional, association) et les booléens
emailNotifications et smsNotifications. Le téléphone conserve ses zéros.
Les libellés restent français. L’id UUID v4 est lu dans la réponse et
n’est jamais envoyé dans un corps. PATCH reste réservé aux usages API.

La liste distingue attente, erreur avec nouvelle tentative et résultat vide.
Le geste vertical fonctionne même sans client. Les actions en cours sont
protégées pendant la requête. La confirmation attend la réponse attendue.
EMAIL_ALREADY_EXISTS conserve le formulaire et pointe vers email_error.
CLIENT_NOT_FOUND en édition invite à revenir à la liste. INVALID_REQUEST
et INVALID_FIELD deviennent des erreurs de saisie. Les réponses 5xx, dont
INTERNAL_ERROR, et les problèmes réseau affichent des messages français.

Délai choisi de dix secondes. Aucune réémission automatique des écritures.
En cas de réponse incertaine, le bouton VÉRIFIER impose une relecture par
UUID ou recherche dans la liste par e-mail avant une nouvelle soumission.
Cette lecture indique la présence de la fiche sans garantir l’origine
d’une écriture. Une suppression incertaine déclenche une actualisation.
Le thème Jost, les cartes, le formulaire et les gestes existants sont
conservés. Seuls les indicateurs, messages et l’actualisation complètent
l’interface. Voir [les identifiants](accessibility-contract.md).

## Contrôles et critères d’acceptation

| Domaine | Résultat |
|---|---|
| Audit, conservation des fichiers locaux et DEMO-v1 | Vérifiés |
| API, Python 3.14.6, macOS 26.6.2 arm64 | Verrou cohérent, 23 distributions compatibles, 34 tests réussis, scénario HTTP réel avec redémarrage réussi |
| Swagger interactif | Chrome, POST 201 avec Location, GET 200 et même UUID, nettoyage 204 puis liste vide. Ressources externes chargées |
| LAN et Safari iPhone | /health validé sur les deux appareils. Accès de Flutter confirmé par GET 200 et affichage de la fiche témoin |
| Client Dart sur Mac | Essai ponctuel sur Uvicorn local, CRUD, accents, téléphone, conflit, lecture après suppression et deuxième DELETE réussis |
| Contrat, erreurs, délais, double envoi, actualisation, gestes et identifiants | 23 tests Flutter réussis, dont 8 tests V1 et 15 nouveaux tests avec HTTP simulé ou conversion JSON |
| Analyse statique | flutter analyze --no-pub sans anomalie, Flutter 3.50.1 et Dart 3.14.0 |
| Compilation iOS et retour arrière | Résolution hors ligne verrouillée et deux builds Release signées vérifiées |
| Installation, réseau depuis Flutter, persistance après relance mobile et XCUITest | Huit parcours réussis, voir [qualification iOS](qualification-ios-v2.md) |
| Extension d’authentification et préparation des scénarios | Documentées uniquement |

La session Safari du Mac a expiré, donc Swagger a été exercé dans Chrome.
La socket locale du moteur de tests nécessitait une exécution autorisée.
Ctrl+C sur le lanceur API a affiché KeyboardInterrupt après l’arrêt effectif
d’Uvicorn. L’API n’a pas été modifiée. Les profils sont temporaires, la
configuration réseau est figée à la compilation et HTTP reste limité
au réseau isolé. Le bundle reste identique et passe à 2.0.0+4. Les 23 tests et l’analyse ont été rejoués avec succès après ce changement. La cible Web n’a pas été qualifiée.

## Préparation de l’automatisation

Après validation, prévoir RequestsLibrary dans demo-automation, une origine
externalisée et une session HTTP commune. MOB-01 devra partir d’une adresse
unique et comparer le compteur à son état initial. API-01 pourra enchaîner
le CRUD, les statuts, Location et les codes d’erreur. HYB-01 pourra créer
par API, actualiser sur mobile, modifier puis contrôler par GET. Conserver
les UUID dès le 201, nettoyer uniquement ces UUID par DELETE en fin de test
et vérifier le 404. La fermeture mobile ne vide plus les données du serveur.

## Livraison locale

Travail sur develop limité à demo-mobile. Les deux fichiers Xcode locaux
restent modifiés hors livraison. Aucun push, fusion, publication ou changement
Robot Framework. Voir [la procédure de configuration](api-configuration.md).

## Qualification de la build 4

La build 3 a été installée le 16 décembre. Le 17, après saisie du code
XCTest sur l’appareil, la piste turquoise des barres de progression a été
repérée. Elle utilise désormais le gris des séparateurs et le segment actif
reste or. Deux assertions du test du thème protègent cette correction.
Après reconstruction et vérification des profils, devicectl a confirmé
2.0.0+4 sur le téléphone. Les 23 tests et flutter analyze sont passés.
La [procédure de renouvellement](api-configuration.md) couvre les deux versions.

| Parcours sur la build 4 | Résultat et preuve |
|---|---|
| 1 — Création | Réussi. Double appui, un POST 201, dix propriétés contrôlées et [confirmation](preuves-ios-v2/build4/created.png) |
| 2 — Création externe | Réussi. Geste sur [liste peuplée](preuves-ios-v2/build4/two.png) et [vide](preuves-ios-v2/build4/fromEmpty.png) |
| 3 — Modification | Réussi. Paris devient Lyon, UUID conservé, [PUT et GET](preuves-ios-v2/build4/http.txt) |
| 4 — Suppression | Réussi. Deux sens, annulation et confirmation, DELETE 204 puis [GET 404](preuves-ios-v2/build4/api.ndjson) |
| 5 — Unicité | Réussi. 409 sans doublon et [formulaire conservé](preuves-ios-v2/build4/conflict.png) |
| 6 — Persistance | Réussi. [Relance mobile](preuves-ios-v2/build4/reopened.png) puis [remise à zéro serveur](preuves-ios-v2/build4/reset.png) |
| 7 — Reprise | Réussi. Panne, 500 simulé, délai, [vérification sans réécriture](preuves-ios-v2/build4/verified.png) et reprise sans réinstallation |
| 8 — Accessibilité | Réussi. [45 identifiants et motifs](accessibility-contract.md) dont cinq dynamiques, avec les limites de visibilité documentées |

Les préconditions, actions, attentes, observations, écarts et corrections
de chaque ligne figurent dans la [matrice détaillée](qualification-ios-v2.md).
Le dernier client a été supprimé. Serveur de test, relais USB et runner
ont été arrêtés. Aucun changement de contrat REST. La synchronisation
est manuelle par geste. En cas de doute après écriture, la présence de la
fiche ne suffit pas à prouver que toutes les nouvelles valeurs ont été enregistrées.

L’API écoute exclusivement sur l’interface privée prévue pendant les essais.
Sans authentification, un autre appareil ayant accès au port pourrait
consulter, modifier et supprimer les clients. HTTP ne garantit ni la
confidentialité ni l’intégrité des échanges. Limiter l’usage à des données
fictives, un réseau de confiance isolé et à la durée de la démonstration.

## Préparation GitHub

Contrôle local de demo-api par git fsck, vérification des 29 fichiers
suivis et recherche ciblée de chemins personnels, adresses privées et clés
dans les trois commits. Aucun signal détecté. Aucun distant configuré.
GitHub a répondu « Repository not found », ce qui ne permet pas de distinguer
absence et accès insuffisant. Après confirmation explicite, vérifier les
droits de création, créer UnqualifiableDemo/demo-api privé vide, confirmer
sa visibilité privée puis pousser main (fcc82e7) et develop (0826061).
Vérifier les deux références distantes. Aucune fusion, aucun tag ni release.

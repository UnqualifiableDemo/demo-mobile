# Qualification iOS V1

> Note de publication V2. Le dépôt demo-automation est privé. Son accès est facultatif pour utiliser cette application. Les constats ci-dessous datent des essais d’origine.

## Déploiement et contrôles développeur

| Contrôle | Résultat |
|---|---|
| Environnement | Flutter 3.50.1, Dart 3.14.0, Xcode 27.2 |
| Analyse Flutter | Aucun problème |
| Tests Flutter | 8 réussis |
| Compilation Release | Réussie pour `fr.unqualifiable.demoMobile` |
| Signature | Équipe Apple du POC fournie localement à Xcode, vérification `codesign --verify --deep --strict` réussie |
| Installation | Réussie sur iPhone 14 Pro physique avec `devicectl` |
| Lancement | Réussi avec `devicectl device process launch`, hors débogueur |

La configuration de signature a été passée à `xcodebuild` lors de la compilation Release. Les paramètres personnels sont conservés hors du dépôt.

## Qualification sur iPhone

Appium 4.0.2, XCUITest 13.1.0 et WebDriverAgent 17.0.2 ont été confirmés dans l’installation locale du POC. Le lanceur du POC utilise Appium sur `127.0.0.1:14723` et le relais USB sur `127.0.0.1:18100`. Appium a répondu sur `/status`. Lors du premier essai, le relais n’a pas pu joindre le port 8100 de WebDriverAgent sur l’iPhone.

Le runner a ensuite été relancé manuellement dans Xcode après vérification de l’état de verrouillage. Le relais et Appium sont devenus disponibles. Appium Inspector a ouvert une session sur `fr.unqualifiable.demoMobile` et affiché la source native de l’application. Les parcours de qualification ont utilisé des sessions temporaires du client Python Appium avec les mêmes services locaux. Le [contrat d’accessibilité](accessibility-contract.md) consigne les sélecteurs exécutés, les attributs observés et les mots-clés vérifiés dans le Libdoc local d’AppiumLibrary 3.2.1. Une stratégie est validée si elle renvoie uniquement la cible dans le contexte prévu, que l’interaction réussit et que son résultat peut être lu dans l’arbre ou confirmé par l’état de l’écran.

## Parcours vérifiés

| Contrôle | Résultat sur iPhone |
|---|---|
| Accueil et création | Accueil vide, formulaire accessible, saisie et confirmation « Client enregistré » |
| Champs | Saisie puis lecture de `value` pour Nom, Prénom, E-mail, Téléphone et Ville. Effacement dans Nom et Ville. |
| Civilité | Les options sont des boutons XCUITest. Pour l’option choisie, `selected=true` et `value=1`. |
| Notifications | Les deux cases sont des switches XCUITest. Cocher puis décocher produit `0 → 1 → 0` dans `value`. |
| Classification | Sélection de « Professionnel » par libellé, de « Particulier » par valeur et d’« Association » par identifiant. Le contrôle fermé passe de Button à StaticText après le choix. Le même identifiant a rouvert le menu après sélection, avec le contrôle entièrement visible. |
| Défilement et clavier | Le glissement vertical permet d’atteindre les cases de notification et ferme le clavier. Les actions restent visibles au-dessus du clavier. |
| Carte et modification | Carte retrouvée à partir de l’e-mail fictif. Le crayon ouvre le formulaire prérempli. Le remplacement de Paris par Lyon est visible sur la carte. |
| Glissements et suppression | La suppression apparaît à droite après un geste vers la gauche et à gauche après le geste inverse. Annuler conserve la carte. Confirmer ramène à la liste vide et affiche le message de suppression. |
| Redémarrage | Un client était présent avant l’arrêt du processus. Une nouvelle session a retrouvé le compteur à zéro et aucune carte. |
| Validation | Un enregistrement à vide révèle les messages de champs obligatoires dans l’arbre. Le formulaire permet ensuite de revenir à l’accueil. |

La recherche par identifiant a été exercée sur le nom, les actions du formulaire, la case e-mail et les actions dynamiques. XPath a été exercé sur le prénom, la case SMS et la carte. Les prédicats ont été exercés sur la civilité, le champ e-mail par type et nom puis par valeur et nom, l’option « Professionnel » par libellé, l’option « Particulier » par valeur et le texte de la carte par préfixe et libellé. La chaîne de classes a été exercée sur le téléphone et le menu à vide. La recherche par classe suivie d’un filtre exact sur `name` a permis de saisir la ville.

L’appel direct de masquage du clavier a laissé le clavier affiché. Le glissement vertical dans le formulaire a fourni une alternative vérifiée. L’arbre natif peut transitoirement contenir uniquement l’application, ou conserver le contenu précédent avec `visible=false`, lors d’une transition. Attendre la cible avant la lecture ou l’action.

## Revue visuelle

Les captures sur iPhone 14 Pro montrent le fond papier, les bandeaux encre avec filet or, les boutons or à angles droits, les champs à bordure fine, les séparateurs et la typographie Jost. Les actions restent visibles au-dessus du clavier. Le défilement rend accessibles les contrôles sous la ligne de flottaison. La carte est découpée à la limite de sa zone pendant les deux glissements et l’action révélée reste lisible. Le dialogue affiche le nom et les deux actions. La revue des écrans capturés est conforme aux adaptations mobiles documentées. [Design system](design-system.md) · [Adaptations mobiles](mobile-design-adaptations.md) · [Captures iOS](captures/ios/README.md)


## Verdict

**GO pour le développement des tests Robot Framework dans `demo-automation`.** La build Release fonctionne sur iPhone physique. Les contrôles interactifs du parcours sont identifiables et les états métier peuvent être vérifiés après action. Le contrat documente les sélecteurs testés, le geste de fermeture du clavier et le changement de type du menu. Les huit tests Flutter passent. La qualification a utilisé la build V1 existante et les mécanismes du POC.

## Requalification de la build 1.0.0+2 — 28 novembre 2026

| Contrôle | Résultat |
|---|---|
| Manifeste | `version: 1.0.0+2`, sans autre modification du code, des ressources ou du thème |
| `dart format lib test` | 11 fichiers contrôlés, 0 modifié |
| `flutter analyze` | Aucun problème |
| `flutter test` | 8 tests réussis |
| Verrou | `flutter pub get --enforce-lockfile --offline` réussi, `pubspec.lock` identique octet par octet |
| `flutter build web` | Build `1.0.0`, numéro `2` dans `build/web/version.json` |
| Compilation Release | `flutter build ios --release --no-codesign`, puis `xcodebuild` Release avec l’équipe Apple fournie localement |
| Signature | `codesign --verify --deep --strict` réussi, équipe identique au certificat local |
| Installation et version | Installation `devicectl` réussie. Version installée `1.0.0`, build `2` |
| Lancement | Réussi avec `devicectl device process launch`, hors débogueur |
| MOB‑01 | 1 essai, 3 exécutions consécutives et 1 essai avec aperçu QuickTime, tous réussis |

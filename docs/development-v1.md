# Bilan de développement V1

Unqualifiable Demo permet de créer, consulter, modifier et supprimer des clients sur iOS et Web. Le formulaire partagé regroupe boutons radio, champs de texte, liste déroulante et cases à cocher. La liste défile verticalement. Chaque carte présente un crayon et révèle l’action de suppression par glissement dans les deux sens. Le dialogue demande une confirmation nominative.

## Architecture

```text
assets/fonts/          Jost 300, 400, 500 et licence OFL
docs/                  Spécifications, contrat sémantique et captures
ios/                   Projet Runner iOS
lib/main.dart          Composition de l’application et injection du dépôt
lib/domain/            Modèles et contrat ClientRepository
lib/data/              Dépôt en mémoire
lib/presentation/      Écrans, formulaire et cartes
lib/presentation/theme/ Thème et jetons visuels
test/                  Tests unitaires et de widgets
web/                   Point d’entrée et manifeste Web
```

Le dépôt asynchrone fournit des instantanés de la liste et attribue un identifiant de chaîne croissant pour la durée du processus. Il applique la validation des données et l’unicité à l’écriture. La présentation reçoit le contrat par injection et affiche les erreurs de saisie et d’unicité au niveau du champ concerné.

L’interface utilise les widgets Flutter standards `TextField`, `RadioListTile`, `CheckboxListTile`, `DropdownButton`, `FilledButton`, `IconButton`, `ListView` et `AlertDialog`. Le glissement repose sur la reconnaissance horizontale native de Flutter. Le thème applique le papier, l’encre et l’or du design system, Jost, les séparateurs, les angles droits et l’absence d’élévation décorative. Les icônes de lancement reprennent le bandeau encre et son filet or. Les autres écarts de dimensions et de focus sont décrits dans les [adaptations mobiles](mobile-design-adaptations.md).

La dépendance officielle `material_ui` fournit les widgets Material et leur localisation française. Flutter 3.50.1 signale l’ancien import Material du SDK comme déprécié. Les polices sont embarquées. Le dépôt et le glissement utilisent les composants du SDK sans bibliothèque spécialisée.

Le [contrat d’accessibilité](accessibility-contract.md) recense les identifiants, les types XCUITest et les stratégies Appium exercées sur l’iPhone. Chrome a servi à vérifier le rôle ou l’action sur le même nœud que l’identifiant pendant le développement.

## Validation

Les commandes utilisent Flutter 3.50.1 et Dart 3.14.0. La compilation iOS utilise Xcode 27.2.

| Contrôle | Résultat |
|---|---|
| `dart format lib test` | 11 fichiers contrôlés |
| `flutter analyze` | Aucun problème |
| `flutter test` | 8 tests réussis, dont 3 unitaires et 5 de widgets |
| `flutter build web` | Build disponible dans `build/web/` |
| `flutter build ios --release --no-codesign` | Application sans signature dans `build/ios/iphoneos/Runner.app` |
| Parcours Chrome | Création, formulaire prérempli, glissements gauche et droite, annulation et confirmation de la suppression |

Les tests Flutter couvrent notamment la présentation simultanée des erreurs, l’unicité de l’e-mail, les états sémantiques et le maintien des actions au-dessus du clavier. La vérification Web a aussi confirmé les rôles des contrôles et l’état des cases à cocher. La validation sur iPhone figure dans le bilan du déploiement ci-dessous.

Dans le formulaire, les champs gardent une clé interne propre pour préserver leur état quand plusieurs messages d’erreur apparaissent. Les contrôles Material qui introduisent un nœud sémantique interne regroupent leur rôle et leur action avec leur identifiant public.

## Captures Web

Les neuf captures suivent le parcours dans Chrome à 430 × 960 pixels logiques. La revue visuelle a contrôlé la palette, les filets, la police Jost, les angles droits et les actions révélées de chaque côté.

| Écran | Capture |
|---|---|
| Accueil vide | [01](captures/01-accueil-vide.png) |
| Formulaire de création | [02](captures/02-formulaire-creation.png) |
| Formulaire renseigné | [03](captures/03-formulaire-renseigne.png) |
| Confirmation de création | [04](captures/04-confirmation-creation.png) |
| Liste des clients | [05](captures/05-liste-clients.png) |
| Formulaire de modification | [06](captures/06-formulaire-modification.png) |
| Carte glissée vers la gauche | [07](captures/07-glissement-gauche.png) |
| Carte glissée vers la droite | [08](captures/08-glissement-droite.png) |
| Dialogue de suppression | [09](captures/09-dialogue-suppression.png) |

## Déploiement iOS

La build Release de `fr.unqualifiable.demoMobile` a été signée avec l’équipe Apple du POC, vérifiée, installée sur l’iPhone physique et lancée hors débogueur. L’analyse Flutter et les huit tests ont été rejoués avec succès. Le [rapport de qualification iOS](qualification-ios-v1.md) consigne les vérifications physiques et Appium.

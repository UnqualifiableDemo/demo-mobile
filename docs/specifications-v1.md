# Spécifications fonctionnelles V1

Unqualifiable Demo est une application française de gestion de clients pour iOS et Web. Elle sert de support aux démonstrations d’automatisation mobile.

L’accueil « Mes clients » affiche le nombre d’enregistrements et une liste défilante ou le message « Aucun client enregistré ». Le bouton « NOUVEAU CLIENT » ouvre le formulaire. Le crayon ouvre le même formulaire avec les données existantes. Les confirmations « Client enregistré » et « Client modifié » affichent le nom complet et une action de retour.

Le formulaire regroupe l’identité, la classification et les préférences. L’identité comprend la civilité (M. ou Mme.), le nom, le prénom, l’adresse e-mail, le téléphone et la ville. La classification propose Particulier, Professionnel et Association dans une liste déroulante. Deux cases contrôlent les notifications par e-mail et par SMS.

Une carte affiche la civilité, le nom complet, les initiales, l’e-mail, les coordonnées facultatives, la classification et les préférences. Le glissement à gauche révèle une action à droite et le glissement à droite la révèle à gauche. Le geste inverse permet de refermer la carte. Une autre carte manipulée ferme la précédente. Le bouton « SUPPRIMER » ouvre un dialogue nominatif et la confirmation met à jour la liste et son compteur.

| Règle | Comportement |
|---|---|
| RG01 à RG03 | Nom, prénom et e-mail obligatoires |
| RG04 | Format e-mail courant contrôlé, avec une partie locale non citée et un domaine valide |
| RG05 | Unicité de l’e-mail sans distinction de casse |
| RG06 | Espaces retirés aux extrémités des saisies |
| RG07 | Téléphone et ville facultatifs, vides représentés par `null` |
| RG08 à RG09 | Civilité et classification obligatoires |
| RG10 | Préférences indépendantes et décochées à la création |
| RG11 | Une saisie invalide ne change aucune donnée |
| RG12 | Une création réussie actualise la liste |
| RG13 | La modification conserve l’identifiant |
| RG14 | L’unicité exclut le client en cours de modification |
| RG15 | Suppression après confirmation explicite |
| RG16 | Annulation sans mutation |
| RG17 à RG18 | Stockage en mémoire et nouveau processus vide |
| RG19 | Compteur calculé à partir de la liste |
| RG20 | Civilité et type non sélectionnés à la création |

L’entité porte un identifiant chaîne stable, les deux énumérations, les coordonnées et les deux booléens. Le contrat asynchrone expose `create`, `findAll`, `findById`, `update` et `delete`.

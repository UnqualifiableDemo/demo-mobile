# Contrat d’accessibilité iOS et Web

> Les noms et courriels fictifs ont été harmonisés après les essais. Les captures originales conservent les anciennes valeurs. Les traces textuelles adaptées ne constituent pas une nouvelle exécution.

Les identifiants sont émis via `Semantics.identifier`. Ils sont indépendants du texte français. Les cartes et les écrans conservent les nœuds de leurs enfants. Dans les identifiants dynamiques, `<id>` correspond à l’identifiant du client, conservé après modification.

| Emplacement | Identifiants |
|---|---|
| Accueil | `clients_screen`, `new_client_button`, `clients_list`, `clients_count`, `empty_clients_message` |
| Formulaire | `client_form`, `civility_male_radio`, `civility_female_radio`, `lastname_input`, `firstname_input`, `email_input`, `phone_input`, `city_input` |
| Classification | `customer_type_dropdown`, `customer_type_individual`, `customer_type_professional`, `customer_type_association` |
| Préférences et actions | `email_notifications_checkbox`, `sms_notifications_checkbox`, `save_client_button`, `cancel_button` |
| Erreurs | `civility_error`, `lastname_error`, `firstname_error`, `email_error`, `customer_type_error` |
| Carte | `client_card_<id>`, `client_name_<id>`, `client_email_<id>`, `edit_client_<id>`, `delete_client_<id>` |
| Confirmation | `success_message`, `back_to_clients_button`, `delete_confirmation_dialog`, `confirm_delete_button`, `cancel_delete_button` |

Les champs utilisent des libellés et exposent le texte saisi via la sémantique d’édition Flutter. Les radios et cases à cocher fournissent leur état par le composant standard. Le choix courant donne le libellé du type de client. Les options sont présentes dans le menu ouvert. Sur iOS, l’action de suppression apparaît dans l’arbre de la carte ouverte. Le crayon porte le libellé « Modifier » suivi du nom du client. Les erreurs sont annoncées via une région dynamique.

## Web dans Chromium

Au démarrage Web, Flutter maintient la sémantique active. Chaque identifiant
est exposé par l’attribut HTML `flt-semantics-identifier`. La liste est
virtualisée. Faire défiler les cartes avant de chercher une fiche hors écran.

| Contrôle | Repère et comportement |
|---|---|
| Actualisation | `[flt-semantics-identifier="refresh_clients_button"]` sur Web uniquement, près de `new_client_button`. Disponible à vide, désactivé pendant le chargement ou la suppression. Sur iOS, tirer la liste vers le bas. |
| Carte | `client_card_<id>`, `edit_client_<id>` et `delete_client_<id>` utilisent l’UUID intégral. Sur Web, la corbeille est visible près du crayon. Tab puis Entrée ou clic ouvrent `delete_confirmation_dialog`. Sur iOS, glisser dans un sens ou dans l’autre. |
| Confirmation | `confirm_delete_button` et `cancel_delete_button` gardent les mêmes identifiants sur les deux plateformes. |
| Saisie | Cibler l’enfant input de l’identifiant du champ et attendre `input:focus[form]` avant de saisir ou de relire la propriété value. |
| Choix | Radios et cases exposent aria-checked. Après sélection, vérifier le nom accessible du bouton du type de client. |

Voir le [guide de démarrage Web](web.md).

## Matrice iOS physique

Types relevés sur iPhone 14 Pro avec Appium/XCUITest. Les noms de classe du tableau prennent le préfixe `XCUIElementType`. « Relevé dans l’arbre » indique une observation XML. Les stratégies alternatives sans mention de validation restent des candidates. Les mots-clés sont ceux du Libdoc local d’AppiumLibrary 3.2.1. Les interactions physiques ont été exécutées avec le client Python Appium.

| Écran | Composant | Flutter | XCUITest | Identifiant | Stratégie | Sélecteur validé ou observation | Alternative | Attribut de vérification | Mot-clé | Particularités |
|---|---|---|---|---|---|---|---|---|---|---|
| Accueil | Écran | Semantics | Other | `clients_screen` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | — |
| Accueil | Nouveau client | FilledButton | Button | `new_client_button` | Accessibility ID | `accessibility_id=new_client_button` | — | visible | Click Element | — |
| Accueil | Liste | ListView | Other | `clients_list` | Accessibility ID | Relevé dans l’arbre | — | visible | Expect Element | Invisible à vide |
| Accueil | Compteur | Text | StaticText | `clients_count` | Accessibility ID | Relevé dans l’arbre | — | value | Get Element Attribute | 0 clients enregistrés / 1 client enregistré |
| Accueil | Message vide | Text | StaticText | `empty_clients_message` | Accessibility ID | `accessibility_id=empty_clients_message` | — | value | Get Element Attribute | — |
| Formulaire | Écran | Semantics | Other | `client_form` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | Nouveau client / Modifier le client |
| Formulaire | Civilité M. | RadioListTile | Button | `civility_male_radio` | Accessibility ID | `accessibility_id=civility_male_radio` | Predicate avec name et label | selected, value | Click Element | selected passe à true et value à 1 |
| Formulaire | Civilité Mme. | RadioListTile | Button | `civility_female_radio` | iOS Predicate String | `predicate=name == "civility_female_radio" AND label == "Mme."` | Accessibility ID pour relire l’état | selected, value | Click Element | selected passe à true et value à 1 |
| Formulaire | Nom | TextField | TextField | `lastname_input` | Accessibility ID | `accessibility_id=lastname_input` | — | value | Input Text / Get Element Attribute | Clear Text validé sur Nom et Ville |
| Formulaire | Prénom | TextField | TextField | `firstname_input` | XPath | `xpath=//XCUIElementTypeTextField[@name="firstname_input"]` | Accessibility ID | value | Input Text / Get Element Attribute | Clear Text validé sur Nom et Ville |
| Formulaire | E-mail | TextField | TextField | `email_input` | iOS Predicate String | `predicate=type == "XCUIElementTypeTextField" AND name == "email_input"` | Accessibility ID | value | Input Text / Get Element Attribute | Clear Text validé sur Nom et Ville |
| Formulaire | Téléphone | TextField | TextField | `phone_input` | iOS Class Chain | `` chain=**/XCUIElementTypeTextField[`name == "phone_input"`] `` | Accessibility ID | value | Input Text / Get Element Attribute | Clear Text validé sur Nom et Ville |
| Formulaire | Ville | TextField | TextField | `city_input` | Class Name + filtre | `class=XCUIElementTypeTextField puis name == city_input` | Accessibility ID | value | Input Text / Get Element Attribute | Clear Text validé sur Nom et Ville |
| Formulaire | Liste déroulante | DropdownButton | Button / StaticText | `customer_type_dropdown` | Accessibility ID | `accessibility_id=customer_type_dropdown` | `` chain=**/XCUIElementTypeButton[`name == "customer_type_dropdown"`] `` à vide | label, value | Click Element | Le type devient StaticText après sélection |
| Menu | Particulier | DropdownMenuItem | StaticText | `customer_type_individual` | iOS Predicate String | `predicate=value == "Particulier"` | — | value du menu fermé | Click Element | Sous Menu contextuel |
| Menu | Professionnel | DropdownMenuItem | StaticText | `customer_type_professional` | iOS Predicate String | `predicate=label == "Professionnel"` | — | value du menu fermé | Click Element | Sous Menu contextuel |
| Menu | Association | DropdownMenuItem | StaticText | `customer_type_association` | Accessibility ID | `accessibility_id=customer_type_association` | — | value du menu fermé | Click Element | Sous Menu contextuel |
| Formulaire | Notifications e-mail | CheckboxListTile | Switch | `email_notifications_checkbox` | Accessibility ID | `accessibility_id=email_notifications_checkbox` | — | value | Click Element | 0 décoché, 1 coché |
| Formulaire | Notifications SMS | CheckboxListTile | Switch | `sms_notifications_checkbox` | XPath | `xpath=//XCUIElementTypeSwitch[@name="sms_notifications_checkbox"]` | Accessibility ID | value | Click Element | 0 décoché, 1 coché |
| Formulaire | Enregistrer | FilledButton | Button | `save_client_button` | Accessibility ID | `accessibility_id=save_client_button` | — | visible, enabled | Click Element | — |
| Formulaire | Annuler | TextButton | Button | `cancel_button` | Accessibility ID | `accessibility_id=cancel_button` | — | visible | Click Element | — |
| Formulaire | Erreur Civilité | Semantics + Text | Other | `civility_error` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | — |
| Formulaire | Erreur Nom | Semantics + Text | Other | `lastname_error` | Accessibility ID | `accessibility_id=lastname_error` | — | label | Get Element Attribute | — |
| Formulaire | Erreur Prénom | Semantics + Text | Other | `firstname_error` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | — |
| Formulaire | Erreur E-mail | Semantics + Text | Other | `email_error` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | — |
| Formulaire | Erreur Type de client | Semantics + Text | Other | `customer_type_error` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | — |
| Confirmation | Message sauvegarde | Text | StaticText | `success_message` | Accessibility ID | Relevé dans l’arbre | — | value | Get Element Attribute | Client enregistré / Client modifié |
| Confirmation | Retour aux clients | FilledButton | Button | `back_to_clients_button` | Accessibility ID | `accessibility_id=back_to_clients_button` | — | visible | Click Element | — |
| Accueil | Carte client | Semantics + GestureDetector | Other | `client_card_<id>` | XPath | `xpath=//*[@name="client_card_<id>"]` | Accessibility ID | visible, boîte | Get Element Location / Get Element Size / Swipe | Le suffixe reste stable à la modification |
| Carte | Nom affiché | Text | StaticText | `client_name_<id>` | Accessibility ID | Relevé dans l’arbre | — | value | Get Element Attribute | — |
| Carte | E-mail affiché | Text | StaticText | `client_email_<id>` | iOS Predicate String | `predicate=name BEGINSWITH "client_email_" AND label == "anne@example.test"` | — | name, label, value | Get Webelements / Get Element Attribute | Clé de recherche à partir de l’e-mail métier |
| Carte | Crayon | IconButton | Button | `edit_client_<id>` | Accessibility ID | `accessibility_id=edit_client_<id>` | — | label, visible | Click Element | Libellé Modifier suivi du nom complet. Peut sortir du cadre lors d’un glissement. |
| Carte | Supprimer | FilledButton | Button | `delete_client_<id>` | Accessibility ID | `accessibility_id=delete_client_<id>` | — | visible, enabled | Click Element | Action révélée par un glissement dans les deux sens |
| Dialogue | Confirmation de suppression | AlertDialog | Other | `delete_confirmation_dialog` | Accessibility ID | Relevé dans l’arbre | — | visible | Expect Element | Contient le message nominatif et les deux actions |
| Dialogue | Annuler | TextButton | Button | `cancel_delete_button` | Accessibility ID | `accessibility_id=cancel_delete_button` | — | visible | Click Element | — |
| Dialogue | Supprimer | FilledButton | Button | `confirm_delete_button` | Accessibility ID | `accessibility_id=confirm_delete_button` | — | visible | Click Element | — |
| Accueil | Retour de suppression | Semantics + Text | Other | `success_message` | Accessibility ID | Relevé dans l’arbre | — | label | Get Element Attribute | Message de suppression sous le compteur |

## Lecture de l’arbre et actions

- `name` reprend l’identifiant Flutter pour les nœuds identifiés. `label` porte le texte français. Sur les champs, `value` porte la saisie. Un champ vide a une valeur absente ou vide. Le prédicat `value == "anne@example.test" AND name == "email_input"` a renvoyé le champ e-mail seul après saisie.
- Les contrôles testés étaient activés. Le booléen `visible` dépend du défilement et des transitions. Les cases e-mail et SMS étaient initialement hors écran dans le formulaire vide. Le menu contextuel et le dialogue ont leur propre sous-arbre. Attendre la présence et la visibilité de la cible après chaque transition.
- Sur les radios, l’état inactif observé est `selected=false` avec `value` absente. Pour les cases à cocher, lire `value` et comparer à `0` ou `1`.
- Pour retrouver une carte sans connaître son identifiant interne, rechercher le nœud `client_email_` par e-mail exact, vérifier qu’il est unique avec `Get Webelements`, puis lire `name` et retirer le préfixe. Appliquer le suffixe à `client_card_`, `edit_client_` ou `delete_client_`. Utiliser l’e-mail courant du client et recalculer le suffixe lorsque le processus a redémarré. Les données et les identifiants sont limités à la durée de vie du processus.
- Pour le glissement horizontal, lire la position et la taille de la carte. Faire partir et arriver le geste à l’intérieur de sa boîte, à mi-hauteur, dans le sens voulu. Attendre ensuite que `delete_client_<id>` soit visible. À l’ouverture du dialogue, vérifier le nom du client puis utiliser l’identifiant de l’action voulue.

| Interaction | Mot-clé selon Libdoc 3.2.1 | Résultat sur iPhone via Appium |
|---|---|---|
| Saisir et effacer | `Input Text    locator    text`, `Clear Text    locator` | Saisie dans les cinq champs, effacement dans Nom et Ville |
| Appuyer, sélectionner, cocher ou décocher | `Click Element    locator` | Boutons, deux radios, deux cases, menu, options, crayon, dialogue |
| Lire valeur ou état | `Get Element Attribute    locator    attribute` | Valeur des champs et du choix, sélection radio, valeur des cases |
| Attendre un état | `Expect Element    locator    visible` | Visibilité contrôlée via le client Appium |
| Défiler ou glisser | `Swipe    start_x=…    start_y=…    end_x=…    end_y=…` | Défilement vertical et glissements horizontaux dans les deux sens |
| Masquer le clavier | `Hide Keyboard    key_name=None`, ou `Swipe` vertical dans le formulaire | Le masquage direct a laissé le clavier affiché. Le glissement dans le formulaire l’a fermé. |
## Attributs relevés

Instantanés XML des états capturés. « — » indique un attribut vide ou absent. Le parent indiqué est l’ancêtre identifié le plus proche dans l’arbre observé. La colonne d’état `selected` du XML n’étant pas fournie par ces instantanés, les valeurs lues directement sur les radios figurent dans la matrice.

<details>
<summary>Nom, libellé, valeur, visibilité et ascendance</summary>

| name | Type XCUITest | label | value | enabled | visible | Ancêtre identifié |
|---|---|---|---|---|---|---|
| `clients_screen` | Other | Mes clients | — | true | true | — |
| `new_client_button` | Button | NOUVEAU CLIENT | — | true | true | — |
| `clients_count` | StaticText | 0 clients enregistrés | 0 clients enregistrés | true | true | — |
| `clients_list` | Other | — | — | true | false, true | — |
| `empty_clients_message` | StaticText | Aucun client enregistré | Aucun client enregistré | true | true | — |
| `client_form` | Other | Nouveau client | — | true | true | — |
| `civility_male_radio` | Button | M. | —, 1 | true | false, true | — |
| `civility_female_radio` | Button | Mme. | —, 1 | true | false, true | — |
| `lastname_input` | TextField | Nom | —, Aumaly | true | false, true | — |
| `firstname_input` | TextField | Prénom | —, Anne | true | true | — |
| `email_input` | TextField | Adresse e-mail | —, anne@example.test | true | true | — |
| `phone_input` | TextField | Téléphone | —, 0612345678 | true | true | — |
| `city_input` | TextField | Ville | —, Paris | true | true | — |
| `customer_type_dropdown` | Button | Sélectionner | — | true | false, true | — |
| `email_notifications_checkbox` | Switch | Notifications par e-mail | 0, 1 | true | false, true | — |
| `sms_notifications_checkbox` | Switch | Notifications par SMS | 0 | true | false, true | — |
| `cancel_button` | Button | ANNULER | — | true | true | — |
| `save_client_button` | Button | ENREGISTRER | — | true | true | — |
| `customer_type_individual` | StaticText | Particulier | Particulier | true | true | — |
| `customer_type_professional` | StaticText | Professionnel | Professionnel | true | true | — |
| `customer_type_association` | StaticText | Association | Association | true | true | — |
| `customer_type_dropdown` | StaticText | Professionnel | Professionnel | true | true | — |
| `success_message` | StaticText | Client enregistré | Client enregistré | true | true | — |
| `back_to_clients_button` | Button | RETOUR AUX CLIENTS | — | true | false, true | — |
| `clients_count` | StaticText | 1 client enregistré | 1 client enregistré | true | true | — |
| `client_card_1` | Other | PROFESSIONNEL / 0612345678 / Paris / Notifications par e-mail : oui / Notifications par SMS : non | — | true | true | — |
| `client_name_1` | StaticText | Mme. Anne Aumaly | Mme. Anne Aumaly | true | true | — |
| `edit_client_1` | Button | Modifier Anne Aumaly | — | true | true | — |
| `client_email_1` | StaticText | anne@example.test | anne@example.test | true | true | — |
| `client_form` | Other | Modifier le client | — | true | true | — |
| `success_message` | StaticText | Client modifié | Client modifié | true | false | — |
| `client_card_1` | Other | PROFESSIONNEL / 0612345678 / Lyon / Notifications par e-mail : oui / Notifications par SMS : non | — | true | true | — |
| `delete_client_1` | Button | SUPPRIMER | — | true | true | — |
| `delete_confirmation_dialog` | Other | — | — | true | true | — |
| `cancel_delete_button` | Button | ANNULER | — | true | true | — |
| `confirm_delete_button` | Button | SUPPRIMER | — | true | true | — |
| `success_message` | Other | Anne Aumaly a été supprimé de la liste. | — | true | true | — |
| `civility_error` | Other | La civilité est obligatoire. | — | true | true | — |
| `lastname_error` | Other | Le nom est obligatoire. | — | true | true | — |
| `firstname_error` | Other | Le prénom est obligatoire. | — | true | true | — |
| `email_error` | Other | L’adresse e-mail est obligatoire. | — | true | true | — |
| `customer_type_error` | Other | Le type de client est obligatoire. | — | true | false | — |

</details>

## V2 — États réseau

Les identifiants V1 restent en place. Le suffixe des cinq identifiants
dynamiques contient l’UUID intégral retourné par le serveur, tirets compris.
Ne pas rechercher un compteur numérique. Le geste d’actualisation cible
clients_list, y compris si empty_clients_message est présent.

| Identifiant | État attendu dans Flutter |
|---|---|
| clients_loading | Chargement sans liste disponible |
| client_saving | Création, modification ou vérification en cours |
| client_deleting | Suppression et lecture de contrôle |
| network_error, timeout_error | Connexion impossible ou délai dépassé |
| server_error | Réponse inattendue ou erreur serveur |
| configuration_error | Origine API invalide |
| retry_clients_button | Nouvelle consultation |
| email_error | Validation locale ou conflit distant sur l’adresse |
| validation_error, client_not_found | Rejet métier ou client absent |
| verification_result | Résultat de la relecture après écriture incertaine |

Le bouton save_client_button conserve son identifiant lorsque son libellé
devient VÉRIFIER. Voir la [qualification physique V2](qualification-ios-v2.md)
pour distinguer les observations XCUITest des tests de widgets.

### Relevé physique du 17 décembre 2026 — 2.0.0+4

[Extraits de l’arbre XCUITest](preuves-ios-v2/build4/xcuitest.json)
organisés par état. Les 26 identifiants statiques principaux, cinq erreurs
V1 et cinq motifs de carte ont été retrouvés. Pour ces derniers, concaténer
le préfixe et l’UUID v4 complet obtenu depuis l’API, sans supprimer les
tirets. Par exemple, edit_client_6065edeb-4746-4cc9-9333-d438ff39c72b
a ouvert l’édition d’Anne. Le glissement révèle delete_client_ avec
le même suffixe, dans les deux sens.

| État du relevé | Observation |
|---|---|
| initial, reset | clients_list présent, visibilité false à vide. Cibler la zone de défilement et vérifier empty_clients_message |
| errors0 | Les cinq erreurs sont présentes. customer_type_error hors écran, faire défiler avant d’exiger sa visibilité |
| choices, filled | Les trois options ont leurs identifiants. Le type choisi est lisible sur le contrôle fermé |
| saving, deleting, loading | client_saving, client_deleting et clients_loading visibles sous latence contrôlée |
| conflict | email_error visible avec le texte du conflit et les champs conservés |
| missing | client_not_found après suppression externe |
| offlineRead, offlineWrite | network_error, retry_clients_button en lecture et save_client_button avec libellé VÉRIFIER en écriture |
| server, timeout, verified | server_error, timeout_error et verification_result observés |

Les deux états configuration_error et validation_error générique n’ont
pas été provoqués physiquement. La build utilise une origine valide et le
formulaire intercepte les erreurs de saisie courantes. Les tests développeur
couvrent les conversions d’erreur correspondantes. Ne pas imposer la
présence systématique des indicateurs transitoires sur un réseau rapide.

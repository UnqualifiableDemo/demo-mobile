# Qualification iOS V2 — 16 décembre 2026

**État intermédiaire.** Safari sur l’iPhone 14 Pro a reçu
`{"status":"ok"}` selon le retour de l’utilisateur. Le Mac avait obtenu
HTTP 200 sur cette même interface privée. Le pare-feu macOS était déjà
désactivé lors du contrôle. Aucun réglage système ou réseau modifié.
Le serveur de test a ensuite été arrêté.

Xcode 27.2 a identifié l’iPhone 14 Pro sous iOS 27.2.1 et devicectl a
retrouvé l’application 1.0.0, build 2. Avant remplacement, la V1 a été
extraite de v1.0.0 puis recompilée en Release dans une copie temporaire.
Les deux builds ont passé codesign --verify --deep --strict. Les deux
profils incluent cet appareil et expirent le 22 décembre 2026 à 03:29 UTC.
La V2 contient la bonne origine LAN et le texte de demande d’accès local.
Le retour V1 a été préparé sans effectuer de réinstallation.

## Matrice physique

Aucune des observations sur le Mac ne vaut validation de ces parcours.

| Parcours | Contrôle à effectuer sur l’iPhone et sur le serveur | Résultat |
|---|---|---|
| 1 | Autorisation locale, liste, création, confirmation, compteur et comparaison des dix propriétés via GET | En attente |
| 2 | POST externe puis geste d’actualisation, carte et compteur | En attente |
| 3 | Édition puis GET avec les nouvelles valeurs et le même UUID | En attente |
| 4 | Glissement, confirmation, disparition de la carte, compteur et GET 404 | En attente |
| 5 | Même adresse avec casse différente, erreur sous le champ, saisie conservée, une seule fiche | En attente |
| 6 | Présence après fermeture et relance mobile, disparition après redémarrage serveur et actualisation | En attente |
| 7 | Serveur arrêté, erreur sans faux succès, reprise après redémarrage sans réinstaller | En attente |
| 8 | Contrôle XCUITest des identifiants V1, des UUID et des états réseau | En attente |

L’installation et le lancement nécessitent l’accord de remplacement.
Suivre la [procédure](api-configuration.md) et le [contrat d’accessibilité](accessibility-contract.md).
Utiliser des adresses fictives uniques, mémoriser les UUID et supprimer
les clients créés par la qualification. Ne redémarrer qu’une instance dédiée.

# Design system — unqualifiable.fr

> **Figé le 2026-11-01 (séance 4)**, validé par le membre. Direction : celle des pages de tutos (`/tuto/atelier-automatisation.html`). Maquette de référence : https://claude.ai/artifact/116U9Vtfm8Sn8hyjPsB746 (fichier `maquettes/maquettes-design.html`).
> On ne rediscute plus ces règles ; une exception se décide au journal.

## 1. Principe

Papier clair pour lire, **bandeaux encre** pour marquer les temps forts (haut de page, « Pour les équipes de recette », pied de page), chacun souligné ou surmonté d'un **filet or de 3 px**. Sections posées sur un filet fin, sans cadre ni ombre. Angles droits partout.

## 2. Couleurs (jetons)

| Jeton | Valeur | Rôle |
|---|---|---|
| `--papier` | `#F5F5F3` | Fond de page |
| `--encre` | `#1A1A18` | Texte principal ; fond des bandeaux |
| `--gris` | `#62625C` | Texte secondaire sur papier |
| `--sur-encre` | `#F5F5F3` | Texte principal sur encre |
| `--sur-encre-2` | `#C8C8C4` | Texte secondaire sur encre |
| `--or` | `#EF9F27` | **Action** (boutons) ; titres de section et chiffres **sur encre** ; filets de 3 px |
| `--or-survol` | `#F0A82A` | Bouton survolé |
| `--or-texte` | `#7A4B0C` | Sur-titres, numéros, petits textes or **sur papier** |
| `--or-fonce` | `#BA7517` | « UN » du logo sur papier ; décor uniquement |
| `--filet` | `#DEDED8` | Séparateurs |
| `--champ` | `#8A8A84` | Bordures des champs (papier et encre) |
| `--blanc` | `#FFFFFF` | Fond du panneau d'inscription |
| `--code-fond` | `#1A1A18` | Bloc de code |
| `--code-*` | titres `#F08A6C`, mots-clés `#C9B8F0`, variables `#EF9F27`, commentaires `#A6A6A0` | Coloration du `.robot` |

**Règles :** une seule couleur d'action (`--or`), jamais pour décorer un texte sur papier. L'or n'est jamais du texte sur fond clair (2,0:1). Une seule famille de gris, chaude.

## 3. Contrastes (WCAG, calculés)

| Paire | Rapport | Verdict |
|---|---|---|
| `#1A1A18` sur `#F5F5F3` | 15,97 | ✅ texte |
| `#62625C` sur `#F5F5F3` | 5,62 | ✅ texte secondaire |
| `#7A4B0C` sur `#F5F5F3` | 6,78 | ✅ petit texte or |
| `#7A4B0C` sur `#FFFFFF` | 7,40 | ✅ |
| `#1A1A18` sur `#EF9F27` (bouton) | 8,02 | ✅ |
| `#1A1A18` sur `#F0A82A` (survol) | 8,58 | ✅ |
| `#EF9F27` sur `#1A1A18` | 8,02 | ✅ or sur encre |
| `#F5F5F3` sur `#1A1A18` | 15,97 | ✅ |
| `#C8C8C4` sur `#1A1A18` | 10,39 | ✅ |
| `#A6A6A0` sur `#1A1A18` | 7,12 | ✅ |
| `#C9B8F0` / `#F08A6C` sur `#1A1A18` (code) | 9,63 / 7,10 | ✅ |
| Bordure `#8A8A84` sur `#F5F5F3` | 3,18 | ✅ bordure (≥ 3) |
| `#BA7517` sur `#F5F5F3` | 3,41 | ❌ texte courant → logo/décor seulement |
| `#EF9F27` sur `#F5F5F3` | 1,99 | ❌ jamais en texte |

## 4. Typographie

- **Une seule police : Jost** (OFL, libre), graisses **300** (texte), **400** (code), **500** (titres, boutons, libellés). Hébergée sur le site, `font-display: swap`. Repli : Futura, Century Gothic, sans-serif.
- **Monospace système** pour le code (`ui-monospace, SF Mono, Menlo, Consolas`), rien à charger.
- La police **Futura Std** hébergée sur le site actuel n'est pas reprise (licence web non vérifiée).
- Échelle : texte 17 px (interligne 1,65) · intertitre 20 px · titre de section 24 → 32 px · grand titre 34 → 64 px (`clamp`). Sur-titres 12 px, capitales, espacement 0,18 em. Libellés de pied 11 px capitales, espacement 0,14 em.
- Fin du titre principal en **graisse 300, couleur or** (sur encre uniquement).
- `text-wrap: balance` sur les titres, `pretty` sur les paragraphes. Colonne de lecture ≤ 65 caractères.

## 5. Espacements, arrondis, ombres

- Échelle base 4 : 4, 8, 12, 16, 20, 24, 28, 32, 40, 48, 56, 64, 72 px. Sections : 72 px (52 px sur téléphone).
- **Arrondis : 0** partout (boutons, champs, panneaux, images).
- **Aucune ombre.** Les objets se séparent par des filets (1 px `--filet`) ou un filet or de 3 px.
- Gouttière : ≥ 20 px sur téléphone ; largeur max 1 200 px.

## 6. Composants

| Composant | Rendu | États |
|---|---|---|
| **Bouton principal** | Fond or, texte encre, 12 px capitales, espacement 0,08 em, 14×20 px, angles droits | survol `--or-survol` ; focus anneau 2 px `--or-fonce` décalé de 4 px ; désactivé : non utilisé |
| **Lien** | Couleur du texte, souligné or, décalage 4 px | survol : couleur pleine ; focus anneau |
| **Champ** | Fond transparent, bordure 1 px `--champ`, angles droits, libellé accessible | focus anneau ; erreur : message texte sous le champ (« Adresse e-mail invalide »), jamais la couleur seule |
| **Formulaire du haut** | Champ + bouton accolés sur une ligne, passent l'un sous l'autre sur téléphone | message de retour sous le formulaire (`aria-live`) |
| **Panneau d'inscription** | Fond blanc, filet or 3 px en haut, champs et bouton pleine largeur | — |
| **Carte** | Filet fin en haut, numéro/libellé or-texte en capitales, titre 20 px, texte gris | — |
| **Chiffres de preuve** | 28 → 40 px graisse 500, chiffres tabulaires, légende 13 px | — |
| **Citation** | Filet or 3 px à gauche, texte 19 px, signature en capitales 12 px | sur encre : texte clair |
| **Bloc de code** | Fond encre, filet or 3 px à gauche, nom du fichier en tête, défilement horizontal interne | — |
| **En-tête** | Logo « sans mention » (16 px de haut), ancres en capitales 12 px (masquées sous 860 px), bouton principal compact ; collant en haut | — |
| **Bandeau encre** | Haut de page, équipes de recette, pied de page ; filet or 3 px | — |
| **FAQ** | `details/summary`, filet entre questions, première ouverte | ouvert/fermé |
| **Portrait** | Photo réelle 3:4, sans arrondi, légende en capitales | — |

## 7. Logo

Version **sans mention** (« Conseil en qualité logicielle » abandonné). Sur papier : UN `#BA7517`, tirets `#8A8A84`, QUALI `#5A5A56`, FIABLE `#1A1A18`. Sur encre : UN `#EF9F27`, tirets `#5A5A56`, QUALI `#A6A6A0`, FIABLE `#F5F5F3`. Sources : `Logos/`.

## 8. Sections de la page et leur rendu

Haut de page → bandeau encre · Problème / Coût → deux cartes · Bénéfices → cartes + bloc de code + chiffres · Mon parcours → carte + portrait · Preuves → liste à filets + citation · Ce que tu reçois → carte + panneau d'inscription · Vidéos → cartes (vignette cliquable, YouTube sans cookie au clic) · Pour les équipes de recette → bandeau encre + citation · Questions → FAQ · Pied → bandeau encre.

## 9. Ce qui est interdit

Arrondis, ombres, dégradés, or en texte sur papier, deuxième couleur d'action, emoji, carrousel, image contenant du texte, animation décorative (seule transition : couleur du bouton, 0,15 s, désactivée si `prefers-reduced-motion`).

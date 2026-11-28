# Adaptations du design system sur mobile

La palette et les règles visuelles proviennent du [design system](design-system.md). Le thème Flutter dans `lib/presentation/theme/` fixe les couleurs, les styles, les espacements et les composants Material. Les trois graisses Jost sont intégrées aux builds avec la licence OFL.

- Le bandeau encre et son filet or de 3 px s’étendent sur la largeur. Les zones sûres protègent le contenu des découpes iOS et les écrans utilisent une gouttière de 20 pixels logiques.
- La colonne est limitée à 720 pixels logiques sur Web. Les bandeaux, titres et séparateurs structurent les écrans. Le formulaire défile indépendamment de ses actions, qui remontent avec le clavier.
- Les boutons, les contrôles de sélection et l’action crayon utilisent des cibles tactiles d’au moins 48 pixels logiques. Les radios gardent leur indicateur circulaire conventionnel et les cases ont des angles droits.
- Les champs utilisent un contour de 1 pixel logique et un contour de focus de 2 pixels logiques. Les boutons intègrent le filet de focus à leur bordure pour le garder visible dans les cartes qui défilent. Les erreurs ajoutent un message explicite sous le contrôle. Le menu déroulant se superpose à la page avec un fond blanc et des angles droits.
- L’avatar carré affiche les initiales. La surface or de suppression apparaît sous la carte pendant le geste et le panneau de confirmation est blanc.
- La carte suit le doigt horizontalement. Une transition fonctionnelle de 150 ms fixe la position finale et tient compte du réglage système de réduction des animations. Les transitions de navigation et du dialogue proviennent des composants de navigation Flutter.
- Les icônes iOS et Web reprennent la composition encre, filet or et papier. Le lancement natif utilise un fond papier.

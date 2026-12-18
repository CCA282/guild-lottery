# Tombola de Guilde 1.0.0

Addon WoW Forever (interface 16001). Tombolas de guilde payées par courrier.

## Installation
Copier le dossier `TombolaGuilde` dans `Interface/AddOns/` de votre installation, puis relancer le jeu.

## Utilisation
- `/tombola` ou le bouton de la minicarte ouvre la fenêtre. Clic droit sur le bouton : options.
- `/tombola test` : mode simulation (aucun courrier réel, rien n'est diffusé). `/tombola test reset` efface ses données.
- Onglet Administrer : maître de guilde et officiers (rang réglable dans les options).

## Fonctionnement du courrier
Le joueur ouvre une boîte aux lettres, clique sur « Acheter un ticket » : l'addon pré-remplit le courrier,
le joueur clique sur « Envoyer ». Quand l'organisateur ouvre sa boîte, l'addon récupère l'or et valide les tickets.
Courriers invalides ou tardifs : onglet Administrer > Remboursements > « Renvoyer ».

## Textures
`Textures/` : PNG/JPG en puissances de deux ; les dimensions utiles figurent dans `Textures.lua`.
Remplacez un fichier par une version plus grande avec le même nom et les mêmes proportions : pour un PNG de même
canevas, rien d'autre à modifier.

# Guild Lottery – Spécification

Version 0.1 · 17 décembre 2026 · Brouillon à valider

## 1. Cadre

Addon pour World of Warcraft Forever (API moderne, interface 16001) permettant d’organiser des tombolas de guilde payées en or par courrier. La référence visuelle est le jeu des huit maquettes. Les libellés sont en français.

## 2. Rôles et droits

| Action | Créateur | Autre maître de guilde ou officier | Membre |
| --- | --- | --- | --- |
| Voir la tombola et l’historique | Oui | Oui | Oui |
| Demander un ticket | Non | Oui | Oui |
| Créer une tombola | Oui, s’il est maître de guilde ou officier | Oui | Non |
| Valider, refuser, rembourser | Oui | Non | Non |
| Fermer, tirer, clôturer | Oui | Non | Non |
| Annuler la tombola | Oui | Non | Non |

Le créateur reçoit l’or : lui seul peut donc constater les paiements. Une seule tombola peut être active à la fois par guilde.

Les droits suivent les grades de guilde. Le maître de guilde est le rang 0. Le grade « officier » est par défaut le rang situé juste en dessous, et reste réglable dans les options par le maître de guilde. Le créateur d’une tombola ne peut pas y participer.

## 3. Navigation

Trois onglets : **Tombola**, **Administrer** (maître de guilde et officiers uniquement) et **Historique**. Les écrans de tirage et de clôture des maquettes reprennent ces libellés et le titre « Administrer ».

## 4. Cycle d’une tombola

| Étape | Effet | Confirmation |
| --- | --- | --- |
| Créer | Saisie du nom, du prix, du maximum de tickets par joueur (3 par défaut) et de la description | Non |
| Ouvrir | Les membres peuvent acheter | Non |
| Fermer | Plus aucun achat ; les tickets en attente sont traités selon le §6 | Oui, avec le nombre de tickets en attente |
| Tirage au sort | Un ticket validé est tiré au hasard, chaque ticket ayant la même chance | Oui |
| Clôturer | Paiement du gain, archivage | Oui, avec le gagnant et les montants |

Une étape franchie ne peut pas être annulée. Le tirage exige au moins un ticket validé.

## 5. Achat et validation d’un ticket

1. Le joueur se place près d’une boîte aux lettres, l’ouvre et clique sur **Acheter un ticket**. L’addon affiche l’onglet d’envoi et pré-remplit le destinataire, l’objet (identifiant de la tombola) et le montant.
2. Le joueur vérifie et clique sur **Envoyer**. Une fois l’envoi réussi, le ticket passe **en attente**.
3. Blizzard prévoit 60 minutes de délai pour l’or envoyé à un autre joueur.
4. Le créateur ouvre sa boîte aux lettres. L’addon reconnaît le courrier, récupère l’or et **valide** le ticket.

La limite par joueur compte les tickets validés et en attente. Affichage : « 1 validé, 1 en attente (2 / 3) ».

Un montant incorrect, un objet non reconnu ou un dépassement de la limite n’est jamais validé automatiquement : le courrier est signalé au créateur, qui le renvoie.

## 6. Refus, annulation et remboursement

- **Refus :** le créateur refuse un ticket en attente. L’or est renvoyé à l’expéditeur et la place se libère.
- **Annulation d’un ticket :** le créateur peut annuler un ticket validé avant le tirage, avec confirmation et remboursement.
- **Courrier arrivé après la fermeture :** ticket refusé et remboursé, même s’il a été envoyé avant. La date d’arrivée fait foi, pas la date de lecture.
- **Annulation de la tombola :** possible avant le tirage ; tous les tickets sont à rembourser.

Chaque remboursement reste listé « à rembourser » jusqu’à l’envoi effectif. La clôture est bloquée tant qu’il en reste.

## 7. Boîte aux lettres

Acheter, valider, rembourser et verser le gain exigent une boîte aux lettres ouverte. Sinon, le bouton est grisé avec le message : « Aucune boîte aux lettres ouverte. Approchez-vous d’une boîte et ouvrez-la. »

L’addon ne peut pas ouvrir la boîte à la place du joueur. Dès qu’elle est ouverte, il pré-remplit le courrier (achat, remboursement, gain) et le joueur clique sur **Envoyer**. Si la récupération automatique de l’or échoue, l’addon désigne le courrier à ouvrir et valide le ticket une fois l’or reçu.

## 8. Gain et banque de guilde

Le partage est fixe : 50 % au gagnant, 50 % à la banque de guilde. S’il reste une pièce de cuivre indivisible, elle va à la banque.

Après le tirage au sort, afin de pouvoir clôturer, on demande à l’organisateur de confirmer qu’il a envoyé le gain au gagnant et déposé l’autre part dans la banque de guilde.

## 9. Synchronisation et historique

Les joueurs connectés échangent les données par messages d’addon sur le canal de guilde :

- **À chaque ouverture de l’addon**, il demande l’état à jour (tombola, tickets, historique).
- **À chaque changement** (ouverture, ticket, validation, tirage), la mise à jour est diffusée aux connectés.
- Le créateur fait référence. S’il est hors ligne, un autre joueur connecté transmet la version la plus récente qu’il possède.
- L’écran affiche « Dernière mise à jour » avec la date. Les restrictions d’addons en instance peuvent retarder la synchronisation.

L’onglet Historique montre la tombola en cours et les trois dernières clôturées, avec gagnant, gain et cagnotte.

## 10. Mode test

La commande `/tombola test` active un mode simulation : droits d’administration, faux joueurs, faux courriers, arrivée instantanée ou tardive, fausse boîte aux lettres et banque de guilde. Aucun or n’est envoyé, rien n’est diffusé à la guilde et les données sont séparées des données réelles. Une bannière « MODE TEST » reste visible.

## 11. Bouton de minicarte et options

Un petit bouton rond, placé au bord de la minicarte, ouvre et ferme l'addon. Il peut être déplacé autour de la carte et sa position est conservée.

Dans **Options > AddOns > Guild Lottery**, une case « Afficher le bouton sur la minicarte » le masque ou l’affiche. La commande `/tombola` ouvre toujours l'addon.

## 12. Textures personnalisées

L’interface utilise les images validées dans `Design/Images/`. Lors de l’implémentation, les ressources nécessaires à l’addon seront intégrées dans `Interface/AddOns/GuildLottery/Textures/`.

- Formats PNG ou JPG (TGA et BLP restent possibles).
- Largeur et hauteur en puissances de deux (64, 256, 512, 1024…).
- PNG pour ce qui demande de la transparence (boutons, tickets, icônes, cadres), JPG pour les fonds opaques.
- L’extension du fichier figure dans le chemin appelé par le code.
- Aucun texte dans les images : les libellés sont écrits par l’addon.
- Si une image manque, une texture standard du jeu la remplace.

Images prévues : fond parchemin, bannière de titre, cadres, boutons et leurs états, tickets (vide, en attente, validé), icône de minicarte, médaille et trophée.

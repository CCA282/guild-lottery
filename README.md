# Guild Lottery

Addon pour **World of Warcraft Forever** (interface 16001) permettant d'organiser et de gérer des tombolas au sein d'une guilde. Les tickets sont achetés en envoyant de l'or par courrier en jeu ; l'organisateur contrôle les paiements, valide les participations et effectue le tirage au sort.

> **État du projet :** l'ancien code de l'addon a été supprimé. Guild Lottery sera réécrit progressivement, par itérations, en s'appuyant sur les maquettes et la spécification conservées dans ce dépôt.

## Présentation

Guild Lottery proposera une interface dédiée aux organisateurs et aux membres :

- Une tombola à la fois par guilde, avec un nom, une description, un prix par ticket et une limite personnalisable par joueur.
- Achat par courrier en jeu : l'addon prépare le courrier avec le bon destinataire, l'objet et le montant. Le joueur n'a plus qu'à l'envoyer.
- Validation des paiements par l'organisateur à la réception de l'or. Les tickets en attente et les tickets validés sont suivis séparément.
- Gestion des participations : validation, refus, annulation et remboursement des tickets.
- Tirage au sort : chaque ticket validé possède la même chance de gagner.
- Répartition de la cagnotte : 50 % pour le gagnant et 50 % pour la banque de guilde.
- Historique des tombolas et de leurs gagnants.
- Synchronisation entre les membres connectés via le canal de guilde.
- Mode test pour simuler les opérations sans envoyer d'or ni modifier les données réelles.

Le créateur de la tombola est responsable de sa gestion et des paiements. Les maîtres de guilde et les officiers peuvent créer une tombola ; seul son créateur peut valider les paiements, gérer les remboursements, lancer le tirage et clôturer la tombola.

## Aperçu de l'interface

### Vue de la tombola
![Interface d'administration - vue de la tombola](Design/Maquettes/admin-vue-tombola.jpg)

### Clôturer une tombola
![Interface d'administration - clôture de la tombola](Design/Maquettes/admin-vue-cloturer.jpg)

### Historique
![Interface d'administration - historique des tombolas](Design/Maquettes/admin-vue-historique.jpg)

Les autres vues sont disponibles dans [Design/Maquettes](Design/Maquettes/).

## Installation

Aucune version installable n'est disponible pour le moment : l'addon est en cours de réécriture.

Le futur dossier de l'addon sera `GuildLottery`, à installer dans `Interface/AddOns/GuildLottery/`.

## Utilisation

Les commandes prévues sont :

- `/tombola` : ouvrir l'interface.
- `/tombola test` : activer le mode simulation.

Ces commandes seront implémentées au fil des itérations.

## Documentation et conception

- [Spécification complète](SPECIFICATION.md)
- [Maquettes de l'interface](Design/Maquettes/)
- [Images de conception validées](Design/Images/)
- [Notes de conception](Design/README.md)

## Développement

Le dépôt contient actuellement uniquement la documentation, les maquettes et les images de conception. Le code de Guild Lottery sera ajouté progressivement, dans le dossier `GuildLottery/`, après validation des différentes étapes de réalisation.

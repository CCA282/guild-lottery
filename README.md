# Tombola de Guilde

Addon pour **World of Warcraft Forever** (interface 16001) qui permet d'organiser et de gérer des tombolas au sein d'une guilde. Les tickets sont achetés en envoyant de l'or par courrier en jeu ; l'organisateur contrôle les paiements, valide les participations et effectue le tirage au sort.

## Présentation

La Tombola de Guilde propose une interface dédiée aux organisateurs et aux membres :

- **Une tombola à la fois par guilde**, avec un nom, une description, un prix par ticket et une limite personnalisable par joueur.
- **Achat par courrier en jeu** : l'addon prépare le courrier avec le bon destinataire, l'objet et le montant. Le joueur n'a plus qu'à l'envoyer.
- **Validation des paiements** par l'organisateur à la réception de l'or. Les tickets en attente et les tickets validés sont suivis séparément.
- **Gestion des participations** : validation, refus, annulation et remboursement des tickets.
- **Tirage au sort** : chaque ticket validé possède la même chance de gagner.
- **Répartition de la cagnotte** : 50 % pour le gagnant et 50 % pour la banque de guilde.
- **Historique** des tombolas et de leurs gagnants.
- **Synchronisation entre les membres connectés** via le canal de guilde.
- **Mode test** pour simuler les opérations sans envoyer d'or ni modifier les données réelles.

Le créateur de la tombola est responsable de sa gestion et des paiements. Les maîtres de guilde et les officiers peuvent créer une tombola ; seul son créateur peut valider les paiements, gérer les remboursements, lancer le tirage et clôturer la tombola.

## Aperçu de l'interface

### Vue de la tombola

![Interface d'administration - vue de la tombola](Design/Maquettes/admin-vue-tombola.jpg)

### Clôturer une tombola

![Interface d'administration - clôture de la tombola](Design/Maquettes/admin-vue-cloturer.jpg)

### Historique

![Interface d'administration - historique des tombolas](Design/Maquettes/admin-vue-historique.jpg)

## Installation

1. Téléchargez l'archive de l'addon.
2. Extrayez le dossier `TombolaGuilde` dans le répertoire `Interface/AddOns/` de votre installation de WoW Forever.
3. Vérifiez que le chemin final est `Interface/AddOns/TombolaGuilde/TombolaGuilde.toc`.
4. Relancez le jeu ou activez l'addon depuis la liste des extensions.

## Utilisation

- `/tombola` ou le bouton de la minicarte ouvre l'interface.
- `/tombola test` active le mode simulation. Aucune opération réelle n'est effectuée.
- L'onglet **Administrer** est réservé au maître de guilde et aux officiers autorisés.
- Les membres consultent la tombola, son état, le nombre de participants et la cagnotte, puis peuvent demander des tickets.

Les opérations liées aux courriers nécessitent d'être près d'une boîte aux lettres et de l'avoir ouverte. L'addon prépare les courriers, mais le joueur doit confirmer leur envoi.

## Documentation et conception

- [Spécification complète](SPECIFICATION.md)
- [Maquettes de l'interface](Design/Maquettes/)
- [Notes de l'addon](TombolaGuilde/LISEZ-MOI.md)

## Développement

Le code source se trouve dans `TombolaGuilde/`. Les maquettes et images de référence sont regroupées dans `Design/Maquettes/`.

Le workflow GitHub Actions prépare automatiquement une archive ZIP de l'addon à chaque mise à jour de la branche principale. L'archive est disponible dans les artefacts de l'exécution correspondante.

# Enquête policière — Projet IA (M1 IG)

Projet de **programmation logique** en Prolog : système d'enquête policière avec interface graphique (SWI-Prolog + XPCE).

## Auteur
- **KEVIN Annop Soraya**   Matricule 1194H-F 
- **RAZANAJAFY  Toavina Larry Emmanuel** Matricule 1211 H-F


## Prérequis

- **SWI-Prolog** (avec support XPCE pour l’interface graphique)  
  - Téléchargement : [https://www.swi-prolog.org/](https://www.swi-prolog.org/)  
  - Sous Windows, l’installateur inclut en général XPCE.

---

## Installation et exécution

1. Cloner ou télécharger le dépôt.
2. Ouvrir SWI-Prolog et charger le fichier :
   ```prolog
   ?- consult('enquete.pl').
   ```
   ou, si vous êtes dans un autre répertoire :
   ```prolog
   ?- consult('chemin/vers/enquete.pl').
   ```
3. Lancer l’interface graphique :
   ```prolog
   ?- start_interface.
   ```

Une fenêtre s’ouvre : choisir un **suspect** et un **crime**, puis utiliser les boutons pour interroger le système.

---

## Fonctionnalités

**Vérifier**  Indique si le suspect sélectionné est coupable ou non du crime choisi. 
 **Tous les coupables**  Affiche la liste des suspects déclarés coupables pour le crime sélectionné. 
 **Pourquoi ?** Affiche les preuves enregistrées pour ce suspect et ce crime (explication du raisonnement). 
 **Quitter**  Ferme l’interface. 

---

## Modèle logique

- **Types de crimes** : assassinat, vol, escroquerie.
- **Suspects** : John, Mary, Alice, Bruno, Sophie.
- **Preuves** : mobile, présence sur les lieux, empreintes, transaction bancaire, fausse identité, identification par témoin.

**Règles de culpabilité :**

- **Vol** : mobile + sur les lieux + empreinte sur l’arme.
- **Assassinat** : mobile + sur les lieux + (empreinte sur l’arme **ou** identification par témoin).
- **Escroquerie** : au moins une preuve (transaction bancaire **ou** fausse identité).

Les faits et les règles sont définis et commentés dans `enquete.pl`.
                    
                    - Projet IA — M1 IG G1
## Auteur
- **KEVIN Annop Soraya**   Matricule 1194H-F 
- **RAZANAJAFY  Toavina Larry Emmanuel** Matricule 1211 H-F



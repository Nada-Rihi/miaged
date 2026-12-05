@"
# MIAGED

Application Flutter de vente de vêtements (TP MIAGE), avec Firebase Firestore.
Testée sur Chrome (web).

## Utilisateurs de test

| Login | Password |
|---|---|
| user1 | password1 |
| user2 | password2 |

## Lancer le projet

    flutter pub get
    flutter run -d chrome

La configuration Firebase est incluse dans le dépôt : aucune installation
côté Firebase n'est nécessaire.

## Détection de catégorie par IA (US#6)

La photo est envoyée à l'API Gemini (Google), qui renvoie la catégorie
(Pantalon, Robe, Bottes, Sac...). Une clé gratuite est nécessaire :

1. Créer une clé sur https://aistudio.google.com (Get API key)
2. Lancer :

    flutter run -d chrome --dart-define=GEMINI_API_KEY=votre_cle

Sans clé, l'application fonctionne entièrement, mais la catégorie affichée
est « Autre ». La clé n'est jamais écrite dans le code.

## Fonctionnalités réalisées

- [x] US#1 : Login (champs vides et utilisateur inconnu gérés)
- [x] US#2 : Liste des vêtements (BottomNavigationBar, données Firestore)
- [x] US#3 : Détail d'un vêtement, ajout au panier
- [x] US#4 : Panier (total, suppression par la croix)
- [x] US#5 : Profil (modification en base, déconnexion)
- [x] US#6 : Ajout d'un vêtement avec catégorie détectée par IA

## Fonctionnalités supplémentaires

- Menu latéral avec filtre par catégorie
- Bannière d'annonces à défilement automatique
- Variantes de couleur (changement de photo au clic)
- Tailles multiples : XXXS à XXXL (vêtements), 24 à 47 (chaussures),
  taille unique pour les sacs et accessoires

## Images utilisées pour l'IA

Photos de vêtements, chaussures et sacs (bottes, sac, pantalon...) testées
via le formulaire d'ajout

## Base de données

Firebase Firestore, collections `users`, `clothes` et `cart`.

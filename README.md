# MIAGED

Application Flutter de vente de vêtements (TP MIAGE), avec Firebase Firestore.

## Utilisateurs de test

| Login | Password |
|---|---|
| user1 | password1 |
| user2 | password2 |

## Lancer le projet

    flutter pub get
    flutter run -d chrome --dart-define=GEMINI_API_KEY=votre_cle

La clé Gemini s'obtient gratuitement sur aistudio.google.com.
Sans clé, l'application fonctionne mais la catégorie détectée est « Autre ».

## Fonctionnalités

- [x] US#1 : Login
- [x] US#2 : Liste des vêtements
- [x] US#3 : Détail d'un vêtement
- [x] US#4 : Panier
- [x] US#5 : Profil
- [x] US#6 : Ajout d'un vêtement, catégorie détectée par IA (Gemini)

## Remarques

- Testé sur Chrome (web).
- Base de données : Firebase Firestore (collections users, clothes, cart).
- Les images ajoutées sont stockées en base64 dans Firestore.
- IA : l'image est envoyée à l'API Gemini qui renvoie la catégorie.

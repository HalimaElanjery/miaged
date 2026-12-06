# MIAGED — Boutique de vêtements

MIAGED est une application de vente de vêtements réalisée avec Flutter Web et Material 3. Elle propose une interface responsive inspirée des boutiques de mode minimalistes. Les produits, les paniers, les favoris et les profils sont gérés avec Firebase Cloud Firestore.

## Application en ligne

[Ouvrir MIAGED](https://devmobile-18e78.web.app/?v=20261206)

## Vidéo de démonstration — solution de secours

La vidéo de démonstration se trouve directement dans le dossier du projet : [miaged.mp4](miaged.mp4). Elle présente les principaux parcours de l’application et pourra être consultée si le site rencontre un problème pendant l’évaluation ou si Gemini est temporairement indisponible (quota gratuit atteint, clé désactivée ou erreur de service). Elle complète le lien en ligne et permet de voir le projet même si la fonction de catégorisation par IA ne répond pas.

## Comptes de démonstration

Utilise les identifiants ci-dessous sur l’écran de connexion. Respecte les majuscules du login.

| Login | Mot de passe |
| --- | --- |
| `Halima` | `halima@123` |
| `Ikram` | `ikram@123` |

Ces comptes sont destinés à la démonstration du projet. Ne réutilise pas ces mots de passe pour un compte personnel.

## Fonctionnalités

### Connexion

- Connexion avec un login et un mot de passe vérifiés dans Firestore (`users/{login}`).
- Champ de mot de passe masqué et messages en cas d’erreur.

### Acheter

- Consultation du catalogue chargé depuis la collection Firestore `clothes`.
- Recherche, filtres par catégorie et accès aux favoris.
- Chaque vêtement présente sa photo, son titre, sa taille et son prix.
- Sélection d’un article pour consulter sa fiche détaillée.

### Détail et panier

- Affichage de la photo, du titre, de la catégorie, de la taille, de la marque et du prix.
- Ajout au panier depuis la fiche du vêtement.
- Consultation des articles du panier, calcul du total et suppression d’un article.

### Profil

- Consultation et mise à jour des informations personnelles enregistrées dans Firestore.
- Login affiché en lecture seule et mot de passe masqué.
- Déconnexion et accès au formulaire d’ajout d’un vêtement.

### Ajout d’un vêtement

- Saisie d’une photo, d’un titre, d’une taille, d’une marque et d’un prix.
- Proposition automatique de catégorie à partir de l’image avec Gemini.
- Enregistrement du vêtement dans Firestore.

## Technologies

- Flutter et Dart
- Material 3
- Firebase Core
- Cloud Firestore
- `image_picker` pour sélectionner une photo
- Gemini pour la détection de catégorie
- Firebase Hosting pour la version Web

## Lancer le projet en local

Prérequis : Flutter et un navigateur compatible, par exemple Google Chrome. La configuration Firebase du projet doit être disponible.

```bash
flutter pub get
flutter run -d chrome
```

## Compiler et déployer la version Web

Depuis la racine du projet :

```bash
flutter build web
firebase deploy --only hosting
```

Firebase Hosting est configuré pour publier le dossier `build/web`.

## Structure principale

```text
lib/
  main.dart
  theme.dart
  models/       Modèle des vêtements
  pages/        Connexion, achat, détail, panier, profil et ajout
  services/     Service de détection de catégorie
  widgets/      Images, cartes produit, favoris et composants partagés
assets/images/  Images locales de l’interface et des catégories
```

## Données Firestore

- `clothes` : vêtements proposés dans le catalogue.
- `users/{login}` : profil utilisateur.
- `users/{login}/cart` : articles du panier.
- `users/{login}/favorites` : vêtements favoris.

Les images des produits peuvent être stockées dans les champs `imageUrl` ou `imageBase64`.

## Images utilisées

### Images de l’interface

Les bannières, images de catégories, image de connexion et illustration du panier vide sont des fichiers locaux dans `assets/images/`. Les noms présents dans le projet incluent notamment `ac1.jpg`, `ac2.jpg`, `ac3.jpg`, `img1p.jpg`, `img2p.jpg`, `img4p.jpg` et `img5p.jpg`.

### Images des vêtements

Les photos des vêtements sont chargées depuis les URL ci-dessous via le relais `wsrv.nl`. Ce relais est utilisé parce que certaines images Pinterest ne s’affichent pas directement dans l’application Web.

- https://wsrv.nl/?url=https://i.pinimg.com/1200x/56/06/21/560621273185747e20de5d5dd000c27a.jpg
- https://wsrv.nl/?url=https://i.pinimg.com/736x/d6/f7/cf/d6f7cf55a49bf3f4ce3f87763e644114.jpg&w=800
- https://wsrv.nl/?url=https://i.pinimg.com/736x/83/5a/0f/835a0fb05d629a93b3ae3d0a41c9ad97.jpg&w=800
- https://wsrv.nl/?url=https://i.pinimg.com/1200x/7a/f7/6d/7af76d5368cb3426de7e3db145d87e3d.jpg&w=800
- https://wsrv.nl/?url=https://i.pinimg.com/736x/e5/db/ab/e5dbabe3218d0924322477e68600d7c3.jpg&w=800
- https://wsrv.nl/?url=https://i.pinimg.com/1200x/ed/41/96/ed419638b362a357a14fe7eada8cb849.jpg&w=800

## Sécurité des identifiants

Les comptes listés ici sont des comptes de test. Les clés API et autres secrets ne doivent pas être ajoutés au README ni commités dans le dépôt. Avant de rendre le dépôt public, vérifier également que les règles Firestore limitent l’accès aux données conformément au cadre du projet.

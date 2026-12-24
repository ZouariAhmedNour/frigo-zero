# 🧊 Frigo Zéro

**L'application anti-gaspillage qui surveille ton frigo à ta place.**
Scanne ton ticket de caisse, retrouve tes aliments dans un frigo 3D animé,
reçois un rappel avant qu'ils ne périment et cuisine ce qui reste.

![CI](https://github.com/ZouariAhmedNour/frigo-zero/actions/workflows/ci.yml/badge.svg)

📱 **[Télécharger l'APK](https://github.com/ZouariAhmedNour/frigo-zero/releases/latest)**

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/fridge_closed.jpg" width="180" alt="Frigo fermé"><br><sub>Frigo fermé</sub></td>
    <td align="center"><img src="docs/screenshots/fridge_open.jpg" width="180" alt="Frigo ouvert"><br><sub>Frigo ouvert</sub></td>
    <td align="center"><img src="docs/screenshots/quick_sheet.jpg" width="180" alt="Actions rapides"><br><sub>Actions rapides</sub></td>
    <td align="center"><img src="docs/screenshots/food_3d.jpg" width="180" alt="Fiche 3D"><br><sub>Fiche 3D</sub></td>
    <td align="center"><img src="docs/screenshots/inventory.jpg" width="180" alt="Inventaire"><br><sub>Inventaire</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/recipes.jpg" width="180" alt="Recettes"><br><sub>Recettes</sub></td>
    <td align="center"><img src="docs/screenshots/recipe_details.jpg" width="180" alt="Détail d’une recette"><br><sub>Détail d’une recette</sub></td>
    <td align="center"><img src="docs/screenshots/profile.jpg" width="180" alt="Profil"><br><sub>Profil</sub></td>
    <td align="center"><img src="docs/screenshots/login.jpg" width="180" alt="Connexion"><br><sub>Connexion</sub></td>
    <td align="center"><img src="docs/screenshots/register.jpg" width="180" alt="Inscription"><br><sub>Inscription</sub></td>
  </tr>
</table>

## ✨ Fonctionnalités

**Compte (Firebase Auth)**
- Inscription email / mot de passe avec **vérification de l'email**
- Connexion email ou **Google**, mot de passe oublié, déconnexion
- Session conservée au redémarrage

**Aliments (Cloud Firestore)**
- CRUD complet, listes **en temps réel**, filtres (urgents, périmés…)
- Suppression par glissement avec **annulation**
- **Règles de sécurité** : chaque utilisateur n'accède qu'à ses données
- Fonctionne **hors ligne**, puis se synchronise

**Fonctionnalités avancées**
- 🧾 **Scan de ticket** : OCR ML Kit + analyse Gemini (Firebase AI Logic), avec un analyseur local de secours
- 📷 **Scan de la date** sur l'emballage
- 🧊 **Frigo 3D animé** (CustomPainter) : les aliments urgents clignotent
- 🥦 **Modèles 3D** des aliments (GLB, Kenney, CC0)
- 🔓 « **Ouvert** » raccourcit la date limite (ex. lait ouvert : 3 jours)
- 💡 **Recettes** proposées à partir des aliments urgents (Gemini + cache + secours local)
- 🔔 **Rappels** programmés à J-2 et le jour J, même app fermée
- 🧠 L'app **apprend** les durées de conservation à partir de tes corrections

**Profil**
- Nom et **photo de profil** (Cloudinary, avec progression)
- Thème clair / sombre / auto, interface en français

## 🏗️ Architecture

MVVM découpée **par fonctionnalité**, avec trois couches :

```
lib/
├── core/            # transversal : erreurs, router, thème, réseau, notifications
└── features/
    ├── auth/        # chaque fonctionnalité contient :
    ├── food/        #   domain/        modèles + interfaces (Dart pur)
    ├── fridge/      #   data/          implémentations Firebase, Cloudinary, ML Kit, Gemini
    ├── scan/        #   presentation/  ViewModels (Riverpod) + vues
    ├── recipes/
    ├── profile/
    └── onboarding/
```

- **Domain** : `FoodItem`, `FoodCategory`, interfaces `FoodRepository`, `AuthRepository`…
- **Data** : `FirestoreFoodRepository`, `FirebaseAuthRepository`, `CloudinaryImageStorage`…
- **Presentation** : ViewModels Riverpod (`Notifier`, `AsyncNotifier`) et widgets
- Les erreurs sont des valeurs : `Result<T>` (`Ok` / `Err`) et une hiérarchie scellée de `Failure`
- **Patterns** : Repository, Adapter, Decorator (cache + secours des recettes), Strategy (analyseurs de ticket)

## 🛠️ Stack

| Domaine | Bibliothèques |
|---|---|
| État / navigation | flutter_riverpod 3, go_router |
| Backend | firebase_auth, google_sign_in, cloud_firestore, firebase_ai |
| Images | Cloudinary (dio), cached_network_image, image_picker |
| IA / vision | google_mlkit_text_recognition, Gemini via Firebase AI Logic |
| 3D / animations | CustomPainter, flutter_3d_controller, flutter_animate |
| Système | flutter_local_notifications, connectivity_plus, shared_preferences |
| Tests | flutter_test, fake_cloud_firestore |

## 🚀 Lancer le projet

```bash
flutter pub get
flutter run
```
Prérequis : Flutter 3.47+, un projet Firebase (Auth email + Google, Firestore,
AI Logic) et un preset Cloudinary **non signé**.

Tests et qualité (exécutés par la CI GitHub Actions à chaque PR) :
```bash
flutter analyze
flutter test
```

## 🔐 Sécurité

- Règles Firestore : propriétaire + email vérifié, validation des champs
- Clé API Firebase restreinte (package + SHA-1, API Firebase uniquement)
- Upload Cloudinary par preset non signé : **aucun secret dans l'app**
- Clé de signature et mots de passe hors du dépôt

## 🔭 Pistes d'amélioration

- **Firebase App Check** pour n'accepter que les requêtes de l'app authentique
- Partage du frigo entre colocataires
- Statistiques de gaspillage évité

## 📄 Crédits

Modèles 3D : [Kenney Food Kit](https://kenney.nl) (CC0) ·
Emojis 3D : [Microsoft Fluent Emoji](https://github.com/microsoft/fluentui-emoji) (MIT)
# 🧊 Frigo Zéro

**L'application anti-gaspillage qui surveille ton frigo à ta place.**
Scanne ton ticket de caisse, retrouve tes aliments dans un frigo 3D animé,
reçois un rappel avant qu'ils ne périment et cuisine ce qui reste.

![CI](https://github.com/ZouariAhmedNour/frigo_zero/actions/workflows/ci.yml/badge.svg)

📱 **[Télécharger l'APK](https://github.com/ZouariAhmedNour/frigo_zero/releases/latest)**

| Frigo 3D | Scan du ticket | Inventaire | Fiche 3D | Recettes | Profil |
|---|---|---|---|---|---|
| ![](docs/screenshots/fridge.png) | ![](docs/screenshots/scan.png) | ![](docs/screenshots/inventory.png) | ![](docs/screenshots/food_3d.png) | ![](docs/screenshots/recipes.png) | ![](docs/screenshots/profile.png) |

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
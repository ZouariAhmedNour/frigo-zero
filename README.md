# 🧊 Frigo Zéro

Application mobile Flutter anti-gaspillage : scanne ton ticket de caisse, visualise ton frigo et reçois des recettes avec les aliments qui vont bientôt périmer.

## Stack
- **Flutter** · architecture **MVVM** organisée par feature
- **Riverpod** (état et injection de dépendances) · **go_router** (navigation)
- **Firebase** Authentication + Cloud Firestore · **Cloudinary** (images)
- **ML Kit** (OCR sur l'appareil) · **Gemini via Firebase AI Logic**

## Architecture
```
lib/
├── core/            # thème, router, widgets et utilitaires partagés
└── features/
    └── <feature>/
        ├── domain/        # modèles + interfaces de repository
        ├── data/          # implémentations (Firebase, Cloudinary, ML Kit…)
        └── presentation/  # views (widgets) + viewmodels (Riverpod Notifiers)
```

## Lancer le projet
```bash
flutter pub get
flutter run
```

## Crédits
Illustrations 3D des aliments : [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) © Microsoft, licence MIT.
Modèles 3D des aliments : [Food Kit](https://kenney.nl/assets/food-kit) © Kenney, licence CC0.
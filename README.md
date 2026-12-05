# PawCare — Adoption & Protection Animale

> *Every pet deserves a home. Give them a new life. Discover our lovely pets.*

**PawCare** est une application mobile Flutter dédiée à l'adoption, à la protection et au bien-être des animaux. Sa particularité est de réunir dans une seule interface l'adoption responsable en refuge et le signalement géolocalisé d'animaux perdus ou trouvés.

## Fonctionnalités principales
- **01 — Home Screen** : message de bienvenue, bannière PawCare, barre de recherche, catégories (`All`, `Dogs`, `Cats`, `Others`), animaux recommandés et accès rapide aux signalements.
- **02 — Explore Screen** : grille responsive (`GridView.builder`), recherche par nom/race/ville, filtres par espèce, tranche d'âge, sexe et favoris.
- **03 — Animal Details Screen** : photo plein format avec double-appui favori, race, âge, sexe, état de santé, coordonnées du refuge (Google Maps & appel), partage et bouton **Adopt Now**.
- **04 — Adoption Form Screen** : formulaire validé avec `TextField`, `RadioListTile` (logement et expérience), `CheckboxListTile` d'engagement et soumission persistée.
- **05 — Lost & Found Screen** : signalement d'animal **Perdu** (`Lost`) ou **Trouvé** (`Found`), filtres, ouverture de la localisation sur Google Maps et partage d'alerte.
- **06 — Profile Screen** : édition du profil, suivi des demandes d'adoption, favoris et signalements avec suppression par balayage (`Dismissible`), et bascule thème clair/sombre.

## Architecture du projet
```text
pawcare/
├── assets/
│   ├── icons/
│   └── images/
├── docs/
│   ├── cahier_des_charges.md
│   └── rapport_integration_ia.md
├── lib/
│   ├── main.dart
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   └── widgets/
├── test/
│   └── widget_test.dart
└── pubspec.yaml
```

## Lancement du projet
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

# PawCare — Adoption & protection animale

PawCare est une application Flutter de démonstration pour l’adoption, les signalements perdus/trouvés et l’annuaire vétérinaire.

## Fonctionnalités

- Accueil, recherche, catégories et recommandations.
- Catalogue, filtres, fiches et demandes d’adoption.
- Signalements, partage et localisation.
- Annuaire vétérinaire, profils, recherche, ville/spécialité, favoris, fiches locales et demandes de rendez-vous.
- Profil, données locales et thèmes clair/sombre.

## Architecture

- lib/models/ — objets et conversion JSON.
- lib/screens/ — pages.
- lib/services/ — état, persistance et intégrations.
- lib/widgets/ — composants réutilisables.
- lib/theme/ — thèmes.
- lib/utils/ — validateurs.
- assets/images/ — images.
- test/ — test widget.

shared_preferences conserve certaines données localement. url_launcher ouvre Maps et le composeur; share_plus utilise le partage natif. Il n’y a pas de backend PawCare et les demandes ne sont pas envoyées à des tiers.

## Lancer et vérifier

~~~bash
flutter pub get
flutter analyze
flutter test
flutter run
~~~

## Livrables

- Cahier des charges : docs/Cahier_des_charges.md
- Rapport IA : docs/Rapport_integration_IA.md
- Rapport de présentation et captures : docs/Rapport_presentation.md
- Dépôt prévu : https://github.com/abdallahmaryem2-source/pawCare12

Avant remise, inscrire les membres et leur répartition réelle des tâches. La visibilité publique du dépôt reste à vérifier : une requête Web non authentifiée a retourné HTTP 404.

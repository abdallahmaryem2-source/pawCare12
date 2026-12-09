# Cahier des charges — PawCare

**Version :** 1.1 — 9 décembre 2026
**Plateforme :** application Flutter/Dart, priorité Android
**Dépôt source prévu :** https://github.com/abdallahmaryem2-source/pawCare12

## 1. Présentation générale

PawCare est une application mobile de démonstration consacrée à l’adoption responsable et au bien-être animal. Elle regroupe un catalogue d’animaux, des demandes d’adoption, des signalements « perdu/trouvé » et un annuaire de vétérinaires. Elle est conçue avec Flutter et Dart, en séparant l’interface, les modèles de données et les services.

La valeur ajoutée visée est de réunir dans une interface mobile les démarches d’un propriétaire ou d’une personne qui souhaite adopter : découvrir un animal, contacter un refuge, signaler une disparition et trouver un vétérinaire.

## 2. Problématique et solution

Les informations d’adoption, d’animaux disparus et de soins peuvent être dispersées. PawCare propose un point d’accès unifié, avec recherche, contact, localisation et partage.

La version actuelle est un prototype local. Les données de démonstration et changements utilisateur sont conservés sur l’appareil. Il n’existe pas de serveur PawCare, de compte authentifié ni de synchronisation. Les demandes ne sont pas transmises aux refuges ou aux cliniques.

## 3. Utilisateurs cibles

| Persona | Besoin | Usage typique |
|---|---|---|
| Personne qui souhaite adopter | Comparer les animaux | Recherche, filtres, fiche, formulaire d’adoption |
| Propriétaire d’un animal | Agir en cas de perte ou découverte | Publier et partager un signalement |
| Personne cherchant des soins | Trouver et contacter un cabinet | Recherche par ville/spécialité, profil, appel/itinéraire |
| Gestionnaire de l’installation (prototype) | Ajouter une fiche vétérinaire personnelle | Créer/modifier une fiche locale |

Les profils et coordonnées vétérinaires du code sont des exemples, pas des contacts réels vérifiés.

## 4. Périmètre fonctionnel

### Inclus

1. Accueil avec recherche rapide, catégories, recommandations et raccourcis.
2. Catalogue avec recherche et filtres par espèce, âge, sexe et favoris.
3. Fiche animale avec informations, favori, partage, coordonnées du refuge et demande d’adoption.
4. Formulaire d’adoption validé et demande locale.
5. Signalement d’animal perdu/trouvé, filtres, carte et partage.
6. Profil avec édition des informations, demandes, favoris, alertes et thème.
7. Annuaire vétérinaire : recherche, filtres ville/spécialité, favoris, profils et fiches personnalisées.
8. Demande locale de rendez-vous et contrôle d’un doublon de créneau sur l’appareil.

### Hors périmètre de cette version

- Authentification/gestion de rôles côté serveur.
- API REST PawCare ou base de données distante.
- Envoi de demande d’adoption ou de rendez-vous à un tiers.
- Vérification des coordonnées des vétérinaires.
- Notifications distantes ou suivi temps réel.

## 5. Exigences fonctionnelles et critères d’acceptation

| ID | Exigence | Critère d’acceptation |
|---|---|---|
| F-01 | Naviguer entre les sections | Les cinq destinations de la barre inférieure sont accessibles. |
| F-02 | Rechercher/filtrer les animaux | La liste répond au texte, espèce, âge, sexe et favoris. |
| F-03 | Voir une fiche animale | Nom, espèce, âge, santé et coordonnées sont présentés. |
| F-04 | Soumettre une demande d’adoption | Champs requis validés; demande visible dans le profil. |
| F-05 | Publier un signalement | Type, espèce, description, localisation et téléphone conservés. |
| F-06 | Contacter/localiser | Ouvrir le composeur ou une recherche Google Maps si disponible. |
| F-07 | Partager une annonce | La feuille de partage native reçoit le texte descriptif. |
| F-08 | Rechercher un vétérinaire | Recherche par nom/cabinet/ville/spécialité; deux filtres combinables. |
| F-09 | Gérer favoris et fiches locales | Favoris persistants; fiches personnalisées modifiables/supprimables. |
| F-10 | Demander un rendez-vous | Champs validés; doublon local refusé; demande listée. |
| F-11 | Modifier profil et thème | Informations et mode clair/sombre persistés localement. |
| F-12 | Gérer liste vide/erreur de stockage | Valeurs par défaut ou état vide sans arrêt brutal. |

## 6. Architecture

Responsabilités du code :

- lib/screens/ : pages et interactions.
- lib/models/ : objets et conversion JSON.
- lib/services/ : état, règles, persistance et intégrations.
- lib/widgets/ : composants réutilisables.
- lib/theme/ : thèmes clair/sombre.
- lib/utils/ : validations.
- assets/images/ : images affichées avec Image.asset.
- android/, ios/, web/, windows/, linux/, macos/ : plateformes Flutter.
- test/ : test widget de navigation et de rendez-vous.

### Diagramme structurel

~~~text
Flutter / MaterialApp
└── PawCareApp (StatefulWidget)
    ├── AnimalService (ChangeNotifier)
    ├── VeterinarianService (ChangeNotifier)
    ├── AppTheme
    └── MainShell (IndexedStack + BottomNavBar)
        ├── HomeScreen
        ├── ExploreScreen
        ├── VeterinarianScreen
        ├── LostFoundScreen
        └── ProfileScreen

Modèles : Animal, AdoptionRequest, LostPet, User,
          Veterinarian, VetAppointment
Services : AnimalService, VeterinarianService,
           MapService, ShareService
Widgets : AnimalCard, PageIntro, BottomNavBar,
          FavoriteButton, CustomButton, etc.
~~~

### Navigation

~~~mermaid
flowchart TD
  App[PawCareApp] --> Shell[MainShell / navigation basse]
  Shell --> Home[Accueil]
  Shell --> Explore[Explorer]
  Shell --> Vets[Annuaire vétérinaire]
  Shell --> Lost[Perdus et trouvés]
  Shell --> Profile[Profil]
  Home -->|recherche ou catégorie| Explore
  Home -->|raccourcis| Lost
  Home -->|raccourci vétérinaire| Vets
  Explore -->|Animal passé au constructeur| Detail[Fiche animal]
  Detail -->|animal passé au constructeur| Adopt[Formulaire adoption]
  Vets -->|Veterinarian passé au constructeur| VetProfile[Fiche vétérinaire]
  VetProfile -->|Veterinarian et service| Appointment[Formulaire rendez-vous]
  Lost --> Maps[Google Maps externe]
  Detail --> External[Maps ou composeur]
  Detail --> Share[Feuille de partage]
  Profile --> AnimalService[AnimalService]
  Appointment --> VetService[VeterinarianService]
~~~

La navigation principale utilise IndexedStack. Les fiches/formulaires sont ouverts avec Navigator.push; les modèles et services passent par les constructeurs. Les formulaires retournent par Navigator.pop.

### Flux d’état

1. Les pages lisent les collections exposées par les services.
2. L’action appelle une méthode du service.
3. Le service modifie l’état puis notifie avec notifyListeners().
4. ListenableBuilder/AnimatedBuilder reconstruit l’interface.
5. Les modèles passent par JSON pour SharedPreferences.

## 7. Modèles de données

| Modèle | Champs représentatifs | Usage |
|---|---|---|
| Animal | id, name, species, breed, age, healthStatus, location, shelterPhone, isFavorite | Catalogue |
| AdoptionRequest | animalId, fullName, phone, housingType, experience, status, createdAt | Demande locale |
| LostPet | name, species, description, location, type, contactPhone, reportedAt | Signalement |
| User | id, name, email, phone, profileImage | Profil |
| Veterinarian | name, clinicName, specialty, city, address, phone, email, hours, rating | Annuaire |
| VetAppointment | veterinarianId, startsAt, petName, ownerName, phone, reason, status | Rendez-vous local |

## 8. Interface et interactions

L’application compose Scaffold, SafeArea, Row, Column, Stack, Positioned, Padding, Container, Expanded, ListView et GridView.builder. Les StatefulWidget gèrent recherche, filtres et formulaires; les composants sans état variable sont des StatelessWidget.

Les interactions s’appuient sur onPressed, onChanged, onTap, InkWell, GestureDetector, double-appui et balayage selon l’écran. Les formulaires utilisent Form, TextFormField et validateurs.

## 9. API, stockage et dépendances

| Élément | Usage réel |
|---|---|
| shared_preferences | Collections JSON et préférences locales |
| url_launcher | Ouvrir Google Maps et le composeur |
| share_plus | Feuille de partage native |
| API distante PawCare | Aucune |
| pubspec.yaml | Dépendances et déclaration assets/images/ |

Les demandes ne sont pas synchronisées ni envoyées à un service distant.

## 10. Exigences non fonctionnelles

- Compatibilité Android et plateformes Flutter configurées.
- Interface Material claire/sombre.
- Listes défilantes et grille construite à la demande.
- Validation et messages d’erreur compréhensibles.
- Organisation modulaire et sources des plateformes préservées.
- Données de démonstration identifiées.

## 11. Vérification observée

Le 9 décembre 2026, flutter analyze n’a signalé aucun problème; flutter test --reporter compact a réussi le test widget principal; flutter build apk --debug a produit l’APK et celui-ci a été lancé sur l’émulateur Pixel 4. Le rapport de présentation contient des captures des cinq onglets principaux, d’une fiche animale, des deux formulaires et d’un profil vétérinaire.

Ces résultats ne confirment ni les coordonnées réelles ni la disponibilité des cliniques.

## 12. Points à confirmer avant remise

- Inscrire les noms des deux membres et leur répartition réelle des tâches.
- Confirmer que le repository est public. Une requête Web non authentifiée a retourné HTTP 404; sa visibilité publique n’est pas confirmée.
- Faire relire les données et le contenu final par le binôme.

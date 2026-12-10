# Rapport d’intégration de l’intelligence artificielle dans le projet PawCare

**Outils utilisés :** ChatGPT et Claude

## 1. Introduction et démarche de travail

Dans le cadre du développement de l’application mobile **PawCare**, nous avons utilisé des outils d’intelligence artificielle, notamment ChatGPT et Claude, afin de faciliter certaines étapes de réalisation du projet.

Ces outils nous ont accompagnées dans l’analyse des besoins, la proposition et l'amélioration du code, la conception de certaines fonctionnalités, l'amélioration de l'interface utilisateur ainsi que la préparation de la documentation technique.

L’utilisation de l’intelligence artificielle ne s’est pas limitée à la génération de code. Les propositions obtenues ont été examinées, adaptées à l’architecture existante et intégrées au projet après vérification.

### Vérifications effectuées

Le 9 décembre 2026, plusieurs vérifications ont été réalisées afin de contrôler le bon fonctionnement de l’application :

- **flutter analyze :** aucune erreur ni anomalie détectée.
- **flutter test --reporter compact :** tous les tests exécutés ont réussi, notamment un test widget portant sur le parcours de rendez-vous.
- **flutter build apk --debug :** compilation Android réussie.
- **Installation et lancement :** l’application a été installée et exécutée sur un émulateur Pixel 4.
- **Captures d’écran :** les principales interfaces ont été observées et enregistrées.

Ces vérifications confirment le bon fonctionnement technique des éléments testés. Cependant, elles ne garantissent pas l'exactitude des coordonnées des vétérinaires ni l'envoi réel des demandes à distance, puisque l'application ne dispose pas actuellement d'un backend.

---

## 2. Cas pratique n° 1 : Création d'un annuaire et gestion des vétérinaires

### Objectif

L'objectif était d'ajouter à PawCare un espace permettant aux utilisateurs de consulter les vétérinaires disponibles, de découvrir leurs informations et de demander un rendez-vous.

### Demande adressée à l'intelligence artificielle

Nous avons demandé à l'IA de développer une fonctionnalité complète de gestion des vétérinaires comprenant :

- Une liste des vétérinaires.
- Des profils détaillés.
- Les spécialités, adresses et numéros de téléphone.
- Une recherche par nom, cabinet, ville ou spécialité.
- Des filtres par ville et spécialité.
- Des formulaires avec validation des données et gestion des erreurs.
- Un système de prise de rendez-vous.

La demande précisait également de respecter l'architecture existante et de ne supprimer aucune fonctionnalité déjà présente.

### Résultat obtenu

À partir de cette demande, plusieurs éléments ont été développés et intégrés :

- Le modèle `Veterinarian`, qui représente les informations d'un vétérinaire.
- Le modèle `VetAppointment`, qui représente un rendez-vous.
- Le service `VeterinarianService`, qui assure la gestion des données et des rendez-vous.
- L'écran de l'annuaire des vétérinaires.
- L'écran de consultation des profils.
- L'écran de création et de modification des fiches.
- Le formulaire de prise de rendez-vous.

Le service permet notamment de vérifier si un vétérinaire possède déjà un rendez-vous au même créneau.

**Exemple de code intégré :**

```dart
Future<bool> bookAppointment(VetAppointment appointment) async {
  final occupied = _appointments.any(
    (existing) =>
        existing.veterinarianId == appointment.veterinarianId &&
        existing.startsAt.isAtSameMomentAs(appointment.startsAt),
  );

  if (occupied) return false;

  _appointments = [..._appointments, appointment]
    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  notifyListeners();

  // Sauvegarde locale des rendez-vous.
  return true;
}
```

### Améliorations et résultats

Après l'intégration, plusieurs améliorations ont été apportées :

- La recherche permet de retrouver un vétérinaire selon plusieurs critères.
- Les filtres par ville et spécialité peuvent être utilisés simultanément.
- Seules les fiches personnalisées peuvent être modifiées, contrairement aux fiches d'exemple.
- Un rendez-vous déjà enregistré sur le même créneau pour le même vétérinaire est refusé.
- L'utilisateur est informé que sa demande est enregistrée localement et qu'elle doit être confirmée.

Un test widget a également permis de vérifier la navigation vers un profil vétérinaire, la création d'un rendez-vous et son enregistrement.

### Limites identifiées

La vérification des disponibilités repose uniquement sur les données enregistrées sur l'appareil. Elle ne permet donc pas de connaître les disponibilités réelles des cliniques vétérinaires ni de confirmer automatiquement un rendez-vous à distance.

---

## 3. Cas pratique n° 2 : Amélioration et validation des formulaires

### Objectif

Afin d'améliorer la qualité de saisie et d'éviter les informations incorrectes, nous avons travaillé sur la validation des formulaires de l'application.

### Demande adressée à l'intelligence artificielle

Nous avons demandé à l'IA d'améliorer les formulaires existants en ajoutant des règles de validation et une meilleure gestion des erreurs.

La demande portait également sur la création de composants réutilisables, la centralisation des règles de validation et la réduction de la duplication du code.

### Résultat obtenu

Un utilitaire commun appelé `FormValidators` a été créé dans le fichier :

`lib/utils/form_validators.dart`

Il regroupe plusieurs règles permettant de vérifier les informations saisies par l'utilisateur, notamment le texte, le numéro de téléphone et l'adresse e-mail.

**Exemple de validation du numéro de téléphone :**

```dart
static String? phone(String? value) {
  final text = value?.trim() ?? '';

  if (text.isEmpty) {
    return 'Le téléphone est obligatoire.';
  }

  if (text.replaceAll(RegExp(r'\D'), '').length < 8) {
    return 'Entrez un numéro valide (au moins 8 chiffres).';
  }

  return null;
}
```

### Améliorations et résultats

Grâce à cette amélioration :

- Les règles de validation sont regroupées dans un seul fichier.
- Les formulaires utilisent `Form` et `TextFormField`.
- Les erreurs sont affichées directement à proximité des champs concernés.
- Les règles peuvent être réutilisées dans plusieurs écrans.
- Les formulaires de rendez-vous, de modification du profil vétérinaire, de signalement et d'adoption disposent de contrôles adaptés.

Le test widget réalisé couvre le parcours de prise de rendez-vous. Toutefois, tous les scénarios de saisie incorrecte n'ont pas encore été automatisés.

Les interfaces des formulaires d'adoption et de rendez-vous ont également été observées sur l'émulateur. Des essais manuels complémentaires restent nécessaires pour vérifier l'ensemble des messages d'erreur.

---

## 4. Cas pratique n° 3 : Intégration de la photo de la page d'accueil

### Objectif

L'objectif était d'améliorer l'apparence de la page d'accueil de PawCare en remplaçant l'image précédente par une nouvelle photographie adaptée à l'identité de l'application.

### Demande adressée

Nous avons fourni une image intitulée « Câlin tendre au jardin.png » et demandé de l'utiliser à la place de la photographie présente sur la première page.

### Résultat obtenu

L'image fournie a été intégrée dans le dossier :

`assets/images/pawcare_home_hero.png`

La référence de l'image dans le fichier `lib/screens/home_screen.dart` a ensuite été modifiée.

**Extrait du code intégré :**

```dart
Image.asset(
  'assets/images/pawcare_home_hero.png',
  height: 180,
  fit: BoxFit.cover,
  alignment: Alignment.topCenter,
)
```

### Améliorations et résultats

- La nouvelle photographie a été intégrée à la bannière de la page d'accueil.
- Le paramètre `BoxFit.cover` permet d'adapter l'image à l'espace disponible.
- L'alignement supérieur permet de conserver un cadrage adapté.
- Les autres images du catalogue et le logo de l'application ont été conservés.
- Le dossier `assets/images/` est déjà déclaré dans le fichier `pubspec.yaml`.

Après cette modification, l'analyse du projet, le test widget et la compilation Android ont réussi. Une capture de l'application confirme également la présence de la nouvelle photographie sur la page d'accueil.

**Remarque :** dans ce cas, l'intelligence artificielle a aidé à intégrer l'image fournie. Elle n'a pas généré ni retouché la photographie originale.

---

## 5. Bilan critique de l'utilisation de l'intelligence artificielle

L'utilisation de ChatGPT et de Claude a représenté une aide importante pendant le développement de PawCare.

### Les principaux avantages

- Gain de temps dans le développement de nouvelles fonctionnalités.
- Aide à l'organisation du code et à la séparation entre modèles, services et interfaces.
- Création de méthodes réutilisables pour éviter la répétition du code.
- Amélioration de l'expérience utilisateur et de la présentation des interfaces.
- Assistance dans la compréhension du code et la préparation de la documentation.

### Les limites et les risques

Malgré ses avantages, l'intelligence artificielle présente certaines limites :

- Elle peut proposer des informations incorrectes ou non vérifiées.
- Le code généré peut nécessiter des adaptations pour respecter l'architecture du projet.
- Elle peut présenter une sauvegarde locale comme une fonctionnalité distante si les explications ne sont pas suffisamment précises.
- Les propositions doivent être testées avant leur intégration définitive.
- Les résultats visuels peuvent nécessiter plusieurs ajustements.

### Validation et contrôle humain

Les modifications ont été contrôlées à travers l'analyse du code Dart, les tests widget, la compilation Android et l'observation des principales interfaces sur l'émulateur.

Cependant, une relecture humaine individuelle n'est pas encore documentée dans le dépôt. Il reste donc nécessaire de préciser les personnes ayant vérifié les modifications et de compléter les tests manuels.

Cette expérience montre que l'intelligence artificielle constitue un outil d'assistance au développement, mais qu'elle ne remplace ni la compréhension du code ni la vérification humaine.



**Conclusion**

L'intégration de l'intelligence artificielle dans le projet PawCare nous a permis de bénéficier d'une assistance tout au long du développement. Elle a facilité la réalisation de nouvelles fonctionnalités, l'amélioration des formulaires et l'intégration des éléments visuels.

Néanmoins, les résultats obtenus ont nécessité des adaptations et des vérifications afin de garantir leur compatibilité avec le projet. Nous avons ainsi constaté que l'utilisation efficace de l'IA repose sur la capacité à formuler des demandes précises, à comprendre les propositions générées et à vérifier leur fonctionnement avant leur utilisation finale.

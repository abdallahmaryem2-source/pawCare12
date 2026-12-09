# Rapport d’intégration de l’intelligence artificielle — PawCare

**Version :** 1.1 — 9 décembre 2026
**Outil documenté :** assistant de programmation IA Codex
**Transparence :** les prompts ci-dessous sont repris ou résumés fidèlement depuis les demandes de la conversation. Les extraits sont tirés de l’implémentation actuelle, et non une transcription intégrale de la réponse brute du modèle.

## 1. Méthode et validation

L’IA a aidé à analyser le projet, proposer et intégrer du code, ajuster l’interface et préparer la documentation. Les changements ont été vérifiés dans le dépôt. Le 9 décembre 2026 :

- flutter analyze : No issues found.
- flutter test --reporter compact : All tests passed; un test widget de parcours.
- flutter build apk --debug : compilation réussie et APK installé/lancé sur l’émulateur Pixel 4.

Ces vérifications ne confirment pas l’exactitude réelle des coordonnées vétérinaires ni l’envoi distant (il n’y a pas de backend). Les parcours visuels des principales pages ont été capturés sur l’émulateur le 9 décembre.

## 2. Cas 1 — Annuaire et gestion des vétérinaires

### Prompt soumis

Extrait de la demande :

> « Ajoute une fonctionnalité complète de gestion des vétérinaires : liste, profils, spécialités, adresses, téléphones et recherche. Ajoute des filtres par ville et spécialité. Améliore les formulaires avec validation et gestion des erreurs. Développe les fonctionnalités complètement […] Respecte l’architecture actuelle […] Ne supprime aucune fonctionnalité existante. »

### Contenu produit et intégré

Le travail a créé les modèles Veterinarian et VetAppointment, un service avec persistance, l’annuaire, les profils, l’éditeur des fiches et le formulaire de rendez-vous.

Extrait représentatif de VeterinarianService :

~~~dart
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
  // La liste est ensuite sérialisée et sauvegardée localement.
  return true;
}
~~~

Fichiers principaux : lib/models/veterinarian.dart, lib/models/vet_appointment.dart, lib/services/veterinarian_service.dart, lib/screens/veterinarian_screen.dart, lib/screens/veterinarian_profile_screen.dart, lib/screens/veterinarian_editor_screen.dart et lib/screens/vet_appointment_form_screen.dart.

### Ajustements et validation

- La recherche couvre nom, cabinet, ville et spécialité; les filtres de ville et spécialité se combinent.
- Seules les fiches personnalisées sont modifiables; les exemples sont protégés.
- Un même créneau pour un même vétérinaire est refusé localement.
- L’interface précise que la demande est conservée sur l’appareil et doit être confirmée.
- Le test widget navigue jusqu’à une fiche vétérinaire, crée un rendez-vous et vérifie son enregistrement.
- Analyse, tests et compilation Android réussis; l’annuaire et le profil ont aussi été observés sur l’émulateur.

### Limite

La disponibilité n’est contrôlée que dans les données locales de cette installation; elle n’est pas vérifiée auprès d’une clinique.

## 3. Cas 2 — Validation partagée des formulaires

### Prompt soumis

Extrait de la demande d’amélioration initiale :

> « Améliore les formulaires avec validation et gestion des erreurs […] Ajoute des pages et des composants réutilisables si nécessaire […] Ne duplique pas le code. »

### Contenu produit et intégré

Un utilitaire commun FormValidators regroupe les règles de saisie réutilisées.

~~~dart
static String? phone(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Le téléphone est obligatoire.';
  if (text.replaceAll(RegExp(r'\D'), '').length < 8) {
    return 'Entrez un numéro valide (au moins 8 chiffres).';
  }
  return null;
}
~~~

Fichier principal : lib/utils/form_validators.dart. Les validateurs sont réutilisés notamment dans le profil et l’éditeur de fiche vétérinaire; le signalement et l’adoption disposent aussi de règles de validation.

### Ajustements et validation

- Les règles pour texte, téléphone et e-mail sont centralisées.
- Les formulaires utilisent Form et TextFormField et affichent les erreurs à proximité des champs.
- Le test widget automatise le parcours de rendez-vous, mais pas toutes les saisies invalides.
- La version courante du formulaire d’adoption et celle du rendez-vous ont été capturées. Le binôme doit encore tester les cas d’erreur manuellement.

## 4. Cas 3 — Photo de la bannière d’accueil

### Prompt soumis

Demande utilisateur :

> « make this photo »

Elle accompagnait le fichier fourni « Câlin tendre au jardin.png » et faisait suite à la demande de remplacer la photo de la première page.

### Contenu produit et intégré

L’IA n’a pas généré ni retouché la photo. Elle a copié l’image fournie dans les assets sous assets/images/pawcare_home_hero.png, puis changé la référence dans lib/screens/home_screen.dart.

~~~dart
Image.asset(
  'assets/images/pawcare_home_hero.png',
  height: 180,
  fit: BoxFit.cover,
  alignment: Alignment.topCenter,
)
~~~

### Ajustements et validation

- La photo choisie par l’étudiante est utilisée; les photos du catalogue et le petit logo ne sont pas remplacés.
- Le cadrage utilise BoxFit.cover et l’alignement haut.
- pubspec.yaml déclare déjà le répertoire assets/images/.
- Analyse, test widget et compilation Android réussis après ce changement.
- La capture actuelle de l’accueil montre effectivement la photo dans l’application.

## 5. Bilan critique

**Apports :** accélération de la création des pages, séparation modèle/service/interface, partage de validateurs et aide documentaire.

**Risques :** l’IA peut inventer des données, présenter le stockage local comme serveur, ou mal cadrer une image. Ces points exigent une relecture et des essais sur appareil.

**Validation disponible :** analyse Dart, test widget, compilation Android et captures des principales pages sur l’émulateur. Une relecture humaine individuelle n’est pas consignée dans le dépôt; le binôme doit renseigner qui a relu et compléter les essais manuels.

## 6. Contributions du binôme à renseigner

Les noms et la répartition des tâches ne sont pas connus à la rédaction de ce rapport :

- Membre 1 : ____________________ — tâches réellement réalisées : ____________________
- Membre 2 : ____________________ — tâches réellement réalisées : ____________________
- Relecture humaine des propositions IA par : ____________________
- Essais manuels effectués par et date : ____________________

Ne pas attribuer à un membre des tâches qu’il n’a pas réalisées.

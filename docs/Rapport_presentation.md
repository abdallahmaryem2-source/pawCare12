# Rapport de présentation de l’application PawCare

**Version :** 1.1 — 9 décembre 2026
**Dépôt source prévu :** https://github.com/abdallahmaryem2-source/pawCare12
**Captures :** émulateur Android Pixel 4, version installée après compilation de l’APK courant, 9 décembre 2026.

## 1. Présentation

PawCare est une application Flutter de démonstration pour l’adoption et le bien-être animal. Elle rassemble un catalogue d’animaux, les demandes d’adoption, les alertes perdu/trouvé et un annuaire vétérinaire.

La navigation principale utilise une barre inférieure et un IndexedStack. L’état partagé est géré par AnimalService et VeterinarianService avec ChangeNotifier. SharedPreferences conserve localement certaines informations.

## 2. Écrans principaux

### 2.1 Accueil

![Accueil PawCare avec la photo fournie](captures/01-accueil-final.png)

L’accueil présente une bannière, une recherche, les catégories, les animaux recommandés et un raccourci vers les vétérinaires. La bannière utilise la photo fournie, intégrée dans les assets du projet.

### 2.2 Explorer les animaux

![Écran Explorer avec recherche, filtres et grille](captures/02-explorer-animaux.png)

La page permet de rechercher les animaux et de filtrer par espèce, âge, sexe ou favoris. La grille est construite à la demande et une carte ouvre la fiche détaillée.

### 2.3 Perdus & Trouvés

![Écran Perdus et Trouvés](captures/03-perdus-trouves.png)

Les annonces montrent le type de signalement, la localisation et la description. Les actions permettent d’ouvrir la carte ou de partager le signalement. Le bouton Signaler ouvre le formulaire de publication.

### 2.4 Profil et thème sombre

![Profil utilisateur en thème sombre](captures/04-profil-mode-sombre.png)

Le profil regroupe les demandes, favoris et alertes. Le thème sombre est sélectionné et conservé localement. Les données affichées sont des exemples.

### 2.5 Annuaire vétérinaire

![Annuaire avec recherche et filtres par ville et spécialité](captures/05-annuaire-veterinaires.png)

L’annuaire affiche les professionnels de démonstration. La recherche, les filtres de ville/spécialité, le filtre favoris et l’accès à la création d’une fiche sont visibles.

## 3. Parcours secondaires représentatifs

### 3.1 Fiche animale

![Fiche détaillée de Milo](captures/06-fiche-animal.png)

La fiche présente la photo, l’âge, le sexe, le profil, l’état de santé, le refuge et les actions favori/partage/adoption. Le double-appui permet aussi d’activer le favori.

### 3.2 Formulaire d’adoption

![Formulaire d’adoption](captures/07-formulaire-adoption.png)

Le formulaire passe l’animal choisi au nouvel écran et préremplit les coordonnées de démonstration. Il recueille le logement, l’expérience et l’engagement de l’adoptant.

### 3.3 Profil vétérinaire

![Profil d’un vétérinaire](captures/08-profil-veterinaire.png)

Le profil regroupe spécialité, description, adresse, téléphone et horaires. Les actions ouvrent l’itinéraire, le composeur téléphonique ou le formulaire de rendez-vous. L’adresse e-mail et le cabinet affichés sont des données de démonstration.

### 3.4 Demande de rendez-vous

![Formulaire de rendez-vous vétérinaire](captures/09-formulaire-rendez-vous.png)

Le formulaire recueille les informations du propriétaire et de l’animal, un motif, une date et une heure. L’écran précise que la demande est conservée localement et doit être confirmée par téléphone.

## 4. Parcours de démonstration orale

1. Depuis l’accueil, montrer la photo, la recherche et les catégories.
2. Dans Explorer, combiner un filtre et la recherche, puis ouvrir une fiche.
3. Expliquer les informations de santé et les actions de contact/partage.
4. Ouvrir le formulaire d’adoption et expliquer les validations.
5. Dans Perdus & Trouvés, montrer les filtres, la carte et le partage.
6. Dans Vétérinaires, chercher un cabinet et filtrer par ville/spécialité.
7. Ouvrir un profil et le rendez-vous; préciser que la demande reste locale.
8. Dans Profil, montrer demandes, favoris, alertes et thème.
9. Expliquer le découpage models/screens/services/widgets.

### Texte oral court

> « PawCare est une application Flutter qui regroupe l’adoption, les signalements d’animaux perdus ou trouvés et la recherche de vétérinaires. Les pages utilisent des widgets Material et les données sont structurées dans des modèles Dart. Les services partagent l’état et conservent certaines informations localement. Google Maps, le téléphone et le partage sont ouverts via les intégrations du téléphone. Cette version est un prototype : elle n’a pas encore de serveur et les demandes ne sont pas envoyées aux refuges ou aux cliniques. »

## 5. Architecture et limites

- Les pages combinent les widgets Material et les layouts Flutter comme Row, Column, Stack, ListView et GridView.builder.
- Les services partagent l’état et notifient l’interface.
- shared_preferences conserve des données sur l’installation actuelle.
- url_launcher ouvre Maps et le composeur; share_plus lance le partage natif.
- Il n’existe pas d’API backend PawCare dans cette version; les données ne sont pas synchronisées.
- Les profils vétérinaires et coordonnées intégrés sont des exemples de démonstration.

## 6. Vérification technique

Le 9 décembre 2026, depuis le dossier du projet :

- flutter analyze — réussi, aucune anomalie détectée.
- flutter test --reporter compact — réussi, test widget de navigation et de rendez-vous.
- flutter build apk --debug — réussi.
- APK courant installé et lancé sur l’émulateur Pixel 4; les neuf captures ci-dessus proviennent de cette exécution.

Ces contrôles ne valident pas l’exactitude réelle des contacts ni la disponibilité des rendez-vous.

## 7. Avant la remise

- Ajouter les noms des deux membres et leur répartition réelle des tâches.
- Confirmer la visibilité publique du dépôt depuis une session non connectée ou le compte enseignant. Une requête Web non authentifiée a retourné HTTP 404; l’accès public n’est donc pas confirmé. Ne pas annoncer le dépôt comme public avant cette vérification.
- Effectuer la relecture humaine des données et du contenu final.

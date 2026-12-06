import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../models/animal.dart';
import '../models/lost_pet.dart';
import '../models/user.dart';
import '../models/adoption_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service centralisant l'état applicatif et la persistance locale via SharedPreferences.
class AnimalService extends ChangeNotifier {
  static const String _favoritesKey = 'pawcare_favorites';
  static const String _requestsKey = 'pawcare_adoption_requests';
  static const String _lostPetsKey = 'pawcare_lost_pets';
  static const String _userKey = 'pawcare_user';
  static const String _darkModeKey = 'pawcare_dark_mode';

  List<Animal> _animals = List<Animal>.from(_initialAnimals);
  List<AdoptionRequest> _adoptionRequests = [];
  List<LostPet> _lostPets = List<LostPet>.from(_initialLostPets);
  User _user = _defaultUser;
  bool _isDarkMode = false;
  bool _isLoaded = false;

  List<Animal> get animals => List.unmodifiable(_animals);
  List<Animal> get favoriteAnimals =>
      _animals.where((a) => a.isFavorite).toList(growable: false);
  List<AdoptionRequest> get adoptionRequests =>
      List.unmodifiable(_adoptionRequests);
  List<LostPet> get lostPets => List.unmodifiable(_lostPets);
  User get user => _user;
  bool get isDarkMode => _isDarkMode;
  bool get isLoaded => _isLoaded;

  /// Charge les préférences et les collections persistées depuis SharedPreferences.
  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final favIds = prefs.getStringList(_favoritesKey);
      if (favIds != null) {
        _animals = _animals
            .map((a) => a.copyWith(isFavorite: favIds.contains(a.id)))
            .toList();
      }

      final requestsJson = prefs.getString(_requestsKey);
      if (requestsJson != null && requestsJson.isNotEmpty) {
        final decoded = jsonDecode(requestsJson) as List<dynamic>;
        _adoptionRequests = decoded
            .map((e) => AdoptionRequest.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      final lostJson = prefs.getString(_lostPetsKey);
      if (lostJson != null && lostJson.isNotEmpty) {
        final decoded = jsonDecode(lostJson) as List<dynamic>;
        _lostPets = decoded
            .map((e) => LostPet.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      final userJson = prefs.getString(_userKey);
      if (userJson != null && userJson.isNotEmpty) {
        _user = User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      }

      _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    } catch (_) {
      // Conserve les données initiales par défaut si le stockage n'est pas disponible.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Retourne le nombre d'animaux disponibles par espèce.
  int countBySpecies(String species) {
    if (species == 'All') return _animals.length;
    return _animals.where((a) => a.species == species).length;
  }

  /// Bascule l'état favori d'un animal et sauvegarde la liste.
  Future<bool> toggleFavorite(String animalId) async {
    bool newValue = false;
    _animals = _animals.map((animal) {
      if (animal.id == animalId) {
        newValue = !animal.isFavorite;
        return animal.copyWith(isFavorite: newValue);
      }
      return animal;
    }).toList();
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = _animals
          .where((a) => a.isFavorite)
          .map((a) => a.id)
          .toList();
      await prefs.setStringList(_favoritesKey, favIds);
    } catch (_) {}

    return newValue;
  }

  /// Ajoute une nouvelle demande d'adoption et l'enregistre localement.
  Future<void> addAdoptionRequest(AdoptionRequest request) async {
    _adoptionRequests = [request, ..._adoptionRequests];
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _adoptionRequests.map((r) => r.toJson()).toList(),
      );
      await prefs.setString(_requestsKey, encoded);
    } catch (_) {}
  }

  /// Ajoute un signalement d'animal perdu ou trouvé.
  Future<void> addLostPet(LostPet lostPet) async {
    _lostPets = [lostPet, ..._lostPets];
    notifyListeners();
    await _persistLostPets();
  }

  /// Supprime un signalement par son identifiant (ex. via balayage).
  Future<LostPet?> removeLostPet(String id) async {
    final index = _lostPets.indexWhere((p) => p.id == id);
    if (index == -1) return null;
    final removed = _lostPets[index];
    _lostPets = List<LostPet>.from(_lostPets)..removeAt(index);
    notifyListeners();
    await _persistLostPets();
    return removed;
  }

  Future<void> _persistLostPets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_lostPets.map((p) => p.toJson()).toList());
      await prefs.setString(_lostPetsKey, encoded);
    } catch (_) {}
  }

  /// Met à jour les informations personnelles de l'utilisateur.
  Future<void> updateUser(User updatedUser) async {
    _user = updatedUser;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(_user.toJson()));
    } catch (_) {}
  }

  /// Bascule entre le thème clair et le thème sombre.
  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, _isDarkMode);
    } catch (_) {}
  }

  static const User _defaultUser = User(
    id: 'user_1',
    name: 'Lina Benali',
    email: 'lina.benali@pawcare.org',
    phone: '+33 6 45 82 19 30',
    profileImage: 'assets/images/pawcarehome.png',
  );

  static final List<Animal> _initialAnimals = [
    const Animal(
      id: 'a1',
      name: 'Milo',
      species: 'Dogs',
      breed: 'Golden Retriever',
      age: '1 an',
      ageGroup: 'Junior',
      gender: 'Mâle',
      description:
          'Milo est un jeune Golden Retriever très affectueux, joueur et sociable avec les enfants comme avec les autres animaux. Il adore les longues balades au parc.',
      healthStatus:
          'Vacciné (CHPPiL + rage), identifié par puce, vermifugé. Bilan vétérinaire excellent.',
      image: 'assets/images/dog_milo.png',
      location: 'Refuge Les Patounes, 14 Rue des Lilas, Lyon',
      shelterPhone: '+33 4 78 12 34 56',
      isFavorite: true,
    ),
    const Animal(
      id: 'a2',
      name: 'Nala',
      species: 'Cats',
      breed: 'Européen Roux',
      age: '2 ans',
      ageGroup: 'Adulte',
      gender: 'Femelle',
      description:
          'Nala est une chatte douce et curieuse qui apprécie le calme d\'un appartement lumineux. Très propre, elle aime se prélasser près d\'une fenêtre ensoleillée.',
      healthStatus:
          'Stérilisée, vaccinée (typhus/coryza), testée FIV/FeLV négative, pucée.',
      image: 'assets/images/cat_nala.png',
      location: 'Refuge Cœur de Velours, 8 Avenue Victor Hugo, Paris',
      shelterPhone: '+33 1 42 68 55 10',
    ),
    const Animal(
      id: 'a3',
      name: 'Luna',
      species: 'Dogs',
      breed: 'Beagle Tricolore',
      age: '3 ans',
      ageGroup: 'Adulte',
      gender: 'Femelle',
      description:
          'Luna est une Beagle pleine d\'énergie et d\'intelligence. Elle recherche un foyer actif qui aime les sorties en nature et les jeux de flair.',
      healthStatus:
          'Stérilisée, vaccinée, détartrage récent effectué, suivi antiparasitaire actif.',
      image: 'assets/images/dog_luna.png',
      location: 'Refuge Havre Animal, 27 Chemin Vert, Bordeaux',
      shelterPhone: '+33 5 56 44 21 09',
    ),
    const Animal(
      id: 'a4',
      name: 'Oscar',
      species: 'Cats',
      breed: 'British Shorthair',
      age: '6 ans',
      ageGroup: 'Senior',
      gender: 'Mâle',
      description:
          'Oscar est un compagnon posé et câlin au tempérament très équilibré. Idéal pour une vie paisible, il accueille chaque retour à la maison avec de doux ronronnements.',
      healthStatus: 'Castré, vaccins à jour, bilan sanguin senior parfait.',
      image: 'assets/images/cat_oscar.png',
      location: 'Refuge Cœur de Velours, 8 Avenue Victor Hugo, Paris',
      shelterPhone: '+33 1 42 68 55 10',
    ),
    const Animal(
      id: 'a5',
      name: 'Coco',
      species: 'Others',
      breed: 'Lapin Bélier Nain',
      age: '8 mois',
      ageGroup: 'Junior',
      gender: 'Femelle',
      description:
          'Coco est une petite lapine curieuse et très gourmande de foin et de verdure fraîche. Habituée à vivre en semi-liberté dans un espace sécurisé.',
      healthStatus: 'Vaccinée (myxomatose et VHD), contrôle dentaire validé.',
      image: 'assets/images/rabbit_coco.png',
      location: 'Maison des NAC & Compagnie, 5 Place Saint-Marc, Nantes',
      shelterPhone: '+33 2 40 89 11 22',
    ),
    const Animal(
      id: 'a6',
      name: 'Kiwi',
      species: 'Others',
      breed: 'Perruche Ondulée',
      age: '1 an',
      ageGroup: 'Junior',
      gender: 'Mâle',
      description:
          'Kiwi est une perruche vive et chanteuse qui égaye la maison dès le matin. Il s\'approche volontiers de la main pour picorer un brin de millet.',
      healthStatus: 'Bilan aviaire complet favorable, plumage sain et actif.',
      image: 'assets/images/bird_kiwi.png',
      location: 'Maison des NAC & Compagnie, 5 Place Saint-Marc, Nantes',
      shelterPhone: '+33 2 40 89 11 22',
    ),
  ];

  static final List<LostPet> _initialLostPets = [
    LostPet(
      id: 'lp1',
      name: 'Rex (Collier bleu)',
      species: 'Dogs',
      description:
          'Chien de taille moyenne type Beagle, très sociable, aperçu près de l\'entrée nord du parc. Porte un collier bleu sans médaille.',
      location: 'Parc de la Tête d\'Or, Lyon',
      type: 'Lost',
      image: 'assets/images/dog_rex.png',
      contactPhone: '+33 6 11 22 33 44',
      reportedAt: DateTime(2026, 12, 2, 17, 30),
    ),
    LostPet(
      id: 'lp2',
      name: 'Chaton roux trouvé',
      species: 'Cats',
      description:
          'Jeune chat roux très docile recueilli devant la boulangerie ce matin. Semble habitué à la maison, mis en sécurité temporaire.',
      location: 'Rue Mouffetard, Paris 5e',
      type: 'Found',
      image: 'assets/images/cat_chaton.png',
      contactPhone: '+33 6 98 76 54 32',
      reportedAt: DateTime(2026, 12, 3, 9, 15),
    ),
  ];
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/veterinarian.dart';
import '../models/vet_appointment.dart';

/// Annuaire local de démonstration et rendez-vous conservés sur l'appareil.
class VeterinarianService extends ChangeNotifier {
  static const _favoritesKey = 'pawcare_veterinarian_favorites';
  static const _appointmentsKey = 'pawcare_vet_appointments';
  static const _customVeterinariansKey = 'pawcare_custom_veterinarians';

  static const _directory = <Veterinarian>[
    Veterinarian(
      id: 'vet_lyon_1',
      name: 'Dr. Camille Moreau',
      clinicName: 'Cabinet des Tilleuls',
      specialty: 'Médecine générale',
      city: 'Lyon',
      address: '14 Rue des Lilas, 69003 Lyon',
      phone: '+33 4 00 00 00 01',
      email: 'contact@tilleuls.example',
      description:
          'Consultations de prévention, vaccinations et suivi du quotidien pour chiens et chats.',
      hours: 'Lun–Ven, 08:30–18:30',
      rating: 4.8,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_lyon_2',
      name: 'Dr. Hugo Bernard',
      clinicName: 'Clinique Rhône Santé Animale',
      specialty: 'Chirurgie',
      city: 'Lyon',
      address: '27 Avenue Félix Faure, 69003 Lyon',
      phone: '+33 4 00 00 00 02',
      email: 'bonjour@rhone-sante.example',
      description:
          'Consultations chirurgicales et accompagnement avant et après intervention.',
      hours: 'Lun–Sam, 09:00–19:00',
      rating: 4.7,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_paris_1',
      name: 'Dr. Sarah Petit',
      clinicName: 'Clinique du Jardin',
      specialty: 'Médecine générale',
      city: 'Paris',
      address: '8 Avenue Victor Hugo, 75016 Paris',
      phone: '+33 1 00 00 00 03',
      email: 'accueil@clinique-jardin.example',
      description:
          'Soins préventifs, consultations de médecine générale et conseils nutritionnels.',
      hours: 'Lun–Ven, 08:00–19:00',
      rating: 4.9,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_paris_2',
      name: 'Dr. Adam Laurent',
      clinicName: 'Centre Félin Paris',
      specialty: 'Médecine féline',
      city: 'Paris',
      address: '21 Rue Mouffetard, 75005 Paris',
      phone: '+33 1 00 00 00 04',
      email: 'soins@centre-felin.example',
      description:
          'Consultations adaptées aux chats et accompagnement des animaux anxieux.',
      hours: 'Mar–Sam, 09:00–18:00',
      rating: 4.8,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_bordeaux_1',
      name: 'Dr. Inès Garnier',
      clinicName: 'Clinique des Quais',
      specialty: 'Dermatologie',
      city: 'Bordeaux',
      address: '27 Chemin Vert, 33000 Bordeaux',
      phone: '+33 5 00 00 00 05',
      email: 'contact@quais-vet.example',
      description:
          'Prise en charge des allergies et affections de la peau et du pelage.',
      hours: 'Lun–Ven, 08:30–18:00',
      rating: 4.7,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_bordeaux_2',
      name: 'Dr. Louis Robert',
      clinicName: 'Vétérinaires de la Garonne',
      specialty: 'Urgences',
      city: 'Bordeaux',
      address: '5 Place Saint-Marc, 33000 Bordeaux',
      phone: '+33 5 00 00 00 06',
      email: 'accueil@garonne-vet.example',
      description:
          'Accueil des urgences et soins rapides pendant les horaires d’ouverture.',
      hours: 'Tous les jours, 08:00–22:00',
      rating: 4.6,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_nantes_1',
      name: 'Dr. Manon Lefèvre',
      clinicName: 'Cabinet Loire Animaux',
      specialty: 'Nouveaux animaux de compagnie',
      city: 'Nantes',
      address: '5 Place Saint-Marc, 44000 Nantes',
      phone: '+33 2 00 00 00 07',
      email: 'bonjour@loire-animaux.example',
      description:
          'Soins et conseils pour lapins, oiseaux et petits mammifères.',
      hours: 'Lun–Ven, 09:00–18:00',
      rating: 4.9,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
    Veterinarian(
      id: 'vet_nantes_2',
      name: 'Dr. Noah Michel',
      clinicName: 'Clinique Vétérinaire Erdre',
      specialty: 'Dentisterie',
      city: 'Nantes',
      address: '18 Quai de Versailles, 44000 Nantes',
      phone: '+33 2 00 00 00 08',
      email: 'soins@erdre-vet.example',
      description:
          'Bilans dentaires, prévention et soins bucco-dentaires pour animaux.',
      hours: 'Lun–Sam, 08:30–18:30',
      rating: 4.8,
      imageAsset: 'assets/images/pawcarehome.png',
    ),
  ];

  final Set<String> _favoriteIds = {};
  final List<Veterinarian> _customVeterinarians = [];
  List<VetAppointment> _appointments = [];
  bool _isLoaded = false;

  List<Veterinarian> get veterinarians =>
      List.unmodifiable([..._directory, ..._customVeterinarians]);
  List<VetAppointment> get appointments => List.unmodifiable(_appointments);
  List<VetAppointment> get upcomingAppointments {
    final now = DateTime.now();
    return _appointments.where((a) => a.startsAt.isAfter(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoaded => _isLoaded;
  List<String> get cities =>
      veterinarians.map((v) => v.city).toSet().toList()..sort();
  List<String> get specialties =>
      veterinarians.map((v) => v.specialty).toSet().toList()..sort();

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _favoriteIds
        ..clear()
        ..addAll(prefs.getStringList(_favoritesKey) ?? const []);
      final customEncoded = prefs.getString(_customVeterinariansKey);
      if (customEncoded != null && customEncoded.isNotEmpty) {
        final customData = jsonDecode(customEncoded) as List<dynamic>;
        _customVeterinarians
          ..clear()
          ..addAll(
            customData.map(
              (item) => Veterinarian.fromJson(item as Map<String, dynamic>),
            ),
          );
      }
      final encoded = prefs.getString(_appointmentsKey);
      if (encoded != null && encoded.isNotEmpty) {
        final data = jsonDecode(encoded) as List<dynamic>;
        _appointments = data
            .map(
              (item) => VetAppointment.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
    } catch (_) {
      // Les fonctionnalités restent disponibles avec des données en mémoire.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String id) async {
    if (!_favoriteIds.add(id)) _favoriteIds.remove(id);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    } catch (_) {}
  }

  /// Crée ou met à jour une fiche ajoutée par l'utilisateur.
  Future<void> saveVeterinarian(Veterinarian veterinarian) async {
    if (!veterinarian.id.startsWith('custom_')) {
      throw ArgumentError.value(
        veterinarian.id,
        'id',
        'Une fiche de démonstration ne peut pas être modifiée.',
      );
    }
    final index = _customVeterinarians.indexWhere(
      (item) => item.id == veterinarian.id,
    );
    if (index == -1) {
      _customVeterinarians.add(veterinarian);
    } else {
      _customVeterinarians[index] = veterinarian;
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _customVeterinariansKey,
        jsonEncode(_customVeterinarians.map((item) => item.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> removeVeterinarian(String id) async {
    if (!id.startsWith('custom_')) return;
    _customVeterinarians.removeWhere((item) => item.id == id);
    _favoriteIds.remove(id);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _customVeterinariansKey,
        jsonEncode(_customVeterinarians.map((item) => item.toJson()).toList()),
      );
      await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    } catch (_) {}
  }

  /// Retourne false si un créneau existe déjà pour ce cabinet.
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
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _appointmentsKey,
        jsonEncode(_appointments.map((a) => a.toJson()).toList()),
      );
    } catch (_) {}
    return true;
  }

  Future<void> cancelAppointment(String id) async {
    _appointments = _appointments.where((a) => a.id != id).toList();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _appointmentsKey,
        jsonEncode(_appointments.map((a) => a.toJson()).toList()),
      );
    } catch (_) {}
  }
}

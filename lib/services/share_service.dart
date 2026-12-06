import 'package:share_plus/share_plus.dart';

import '../models/animal.dart';
import '../models/lost_pet.dart';

/// Service chargé du partage natif des fiches animaux et des avis de recherche.
class ShareService {
  ShareService._();

  /// Partage le profil d'un animal à adopter via la feuille de partage système.
  static Future<void> shareAnimal(Animal animal) async {
    final message =
        'Découvrez ${animal.name} sur PawCare !\n'
        '${animal.breed} (${animal.age}, ${animal.gender})\n'
        'Refuge : ${animal.location}\n'
        'Santé : ${animal.healthStatus}\n\n'
        'Every pet deserves a home. #PawCare #Adoption';
    await SharePlus.instance.share(
      ShareParams(text: message, subject: 'Adoption PawCare : ${animal.name}'),
    );
  }

  /// Partage un signalement d'animal perdu ou trouvé.
  static Future<void> shareLostPet(LostPet pet) async {
    final badge = pet.type == 'Lost' ? 'ANIMAL PERDU' : 'ANIMAL TROUVÉ';
    final message =
        '[$badge - PawCare]\n'
        'Nom / Description : ${pet.name}\n'
        'Espèce : ${pet.species}\n'
        'Secteur : ${pet.location}\n'
        'Détails : ${pet.description}\n'
        'Contact : ${pet.contactPhone}';
    await SharePlus.instance.share(
      ShareParams(text: message, subject: '$badge : ${pet.name}'),
    );
  }
}

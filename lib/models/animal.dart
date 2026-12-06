/// Modèle représentant un animal disponible à l'adoption dans PawCare.
class Animal {
  const Animal({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.ageGroup,
    required this.gender,
    required this.description,
    required this.healthStatus,
    required this.image,
    required this.location,
    required this.shelterPhone,
    this.isFavorite = false,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String species; // 'Dogs', 'Cats', 'Others'
  final String breed;
  final String age;
  final String ageGroup; // 'Junior', 'Adulte', 'Senior'
  final String gender; // 'Mâle', 'Femelle'
  final String description;
  final String healthStatus;
  final String image;
  final String location;
  final String shelterPhone;
  final bool isFavorite;
  final bool isAvailable;

  Animal copyWith({
    String? id,
    String? name,
    String? species,
    String? breed,
    String? age,
    String? ageGroup,
    String? gender,
    String? description,
    String? healthStatus,
    String? image,
    String? location,
    String? shelterPhone,
    bool? isFavorite,
    bool? isAvailable,
  }) {
    return Animal(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      ageGroup: ageGroup ?? this.ageGroup,
      gender: gender ?? this.gender,
      description: description ?? this.description,
      healthStatus: healthStatus ?? this.healthStatus,
      image: image ?? this.image,
      location: location ?? this.location,
      shelterPhone: shelterPhone ?? this.shelterPhone,
      isFavorite: isFavorite ?? this.isFavorite,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'ageGroup': ageGroup,
      'gender': gender,
      'description': description,
      'healthStatus': healthStatus,
      'image': image,
      'location': location,
      'shelterPhone': shelterPhone,
      'isFavorite': isFavorite,
      'isAvailable': isAvailable,
    };
  }

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'] as String,
      name: json['name'] as String,
      species: json['species'] as String,
      breed: json['breed'] as String,
      age: json['age'] as String,
      ageGroup: (json['ageGroup'] as String?) ?? 'Adulte',
      gender: json['gender'] as String,
      description: json['description'] as String,
      healthStatus:
          (json['healthStatus'] as String?) ??
          'Vacciné, identifié par puce et suivi vétérinaire à jour.',
      image: json['image'] as String,
      location: json['location'] as String,
      shelterPhone: (json['shelterPhone'] as String?) ?? '+33 1 42 68 55 00',
      isFavorite: (json['isFavorite'] as bool?) ?? false,
      isAvailable: (json['isAvailable'] as bool?) ?? true,
    );
  }
}

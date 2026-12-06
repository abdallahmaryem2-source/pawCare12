/// Modèle représentant un signalement d'animal perdu ou trouvé.
class LostPet {
  const LostPet({
    required this.id,
    required this.name,
    required this.species,
    required this.description,
    required this.location,
    required this.type,
    required this.image,
    required this.contactPhone,
    required this.reportedAt,
  });

  final String id;
  final String name;
  final String species; // 'Dogs', 'Cats', 'Others'
  final String description;
  final String location;
  final String type; // 'Lost' ou 'Found'
  final String image;
  final String contactPhone;
  final DateTime reportedAt;

  LostPet copyWith({
    String? id,
    String? name,
    String? species,
    String? description,
    String? location,
    String? type,
    String? image,
    String? contactPhone,
    DateTime? reportedAt,
  }) {
    return LostPet(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      description: description ?? this.description,
      location: location ?? this.location,
      type: type ?? this.type,
      image: image ?? this.image,
      contactPhone: contactPhone ?? this.contactPhone,
      reportedAt: reportedAt ?? this.reportedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'description': description,
      'location': location,
      'type': type,
      'image': image,
      'contactPhone': contactPhone,
      'reportedAt': reportedAt.toIso8601String(),
    };
  }

  factory LostPet.fromJson(Map<String, dynamic> json) {
    return LostPet(
      id: json['id'] as String,
      name: json['name'] as String,
      species: json['species'] as String,
      description: json['description'] as String,
      location: json['location'] as String,
      type: json['type'] as String,
      image: json['image'] as String,
      contactPhone: (json['contactPhone'] as String?) ?? '+33 6 12 34 56 78',
      reportedAt:
          DateTime.tryParse((json['reportedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

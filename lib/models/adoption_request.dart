/// Modèle représentant une demande d'adoption soumise par un utilisateur.
class AdoptionRequest {
  const AdoptionRequest({
    required this.id,
    required this.animalId,
    required this.animalName,
    required this.animalImage,
    required this.fullName,
    required this.phone,
    required this.housingType,
    required this.experience,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String animalId;
  final String animalName;
  final String animalImage;
  final String fullName;
  final String phone;
  final String housingType;
  final String experience;
  final String status;
  final DateTime createdAt;

  AdoptionRequest copyWith({
    String? id,
    String? animalId,
    String? animalName,
    String? animalImage,
    String? fullName,
    String? phone,
    String? housingType,
    String? experience,
    String? status,
    DateTime? createdAt,
  }) {
    return AdoptionRequest(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      animalName: animalName ?? this.animalName,
      animalImage: animalImage ?? this.animalImage,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      housingType: housingType ?? this.housingType,
      experience: experience ?? this.experience,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animalId': animalId,
      'animalName': animalName,
      'animalImage': animalImage,
      'fullName': fullName,
      'phone': phone,
      'housingType': housingType,
      'experience': experience,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AdoptionRequest.fromJson(Map<String, dynamic> json) {
    return AdoptionRequest(
      id: json['id'] as String,
      animalId: json['animalId'] as String,
      animalName: (json['animalName'] as String?) ?? 'Animal',
      animalImage:
          (json['animalImage'] as String?) ?? 'assets/images/dog_milo.png',
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      housingType: json['housingType'] as String,
      experience: json['experience'] as String,
      status: json['status'] as String,
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

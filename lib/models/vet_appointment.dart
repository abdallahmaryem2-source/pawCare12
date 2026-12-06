class VetAppointment {
  const VetAppointment({
    required this.id,
    required this.veterinarianId,
    required this.veterinarianName,
    required this.clinicName,
    required this.city,
    required this.address,
    required this.startsAt,
    required this.petName,
    required this.ownerName,
    required this.phone,
    required this.reason,
    this.status = 'À confirmer',
  });

  final String id;
  final String veterinarianId;
  final String veterinarianName;
  final String clinicName;
  final String city;
  final String address;
  final DateTime startsAt;
  final String petName;
  final String ownerName;
  final String phone;
  final String reason;
  final String status;

  Map<String, dynamic> toJson() => {
    'id': id,
    'veterinarianId': veterinarianId,
    'veterinarianName': veterinarianName,
    'clinicName': clinicName,
    'city': city,
    'address': address,
    'startsAt': startsAt.toIso8601String(),
    'petName': petName,
    'ownerName': ownerName,
    'phone': phone,
    'reason': reason,
    'status': status,
  };

  factory VetAppointment.fromJson(Map<String, dynamic> json) => VetAppointment(
    id: json['id'] as String,
    veterinarianId: json['veterinarianId'] as String,
    veterinarianName: json['veterinarianName'] as String,
    clinicName: json['clinicName'] as String,
    city: json['city'] as String,
    address: json['address'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
    petName: json['petName'] as String,
    ownerName: json['ownerName'] as String,
    phone: json['phone'] as String,
    reason: json['reason'] as String,
    status: (json['status'] as String?) ?? 'À confirmer',
  );
}

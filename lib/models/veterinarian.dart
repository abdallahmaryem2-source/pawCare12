class Veterinarian {
  const Veterinarian({
    required this.id,
    required this.name,
    required this.clinicName,
    required this.specialty,
    required this.city,
    required this.address,
    required this.phone,
    required this.email,
    required this.description,
    required this.hours,
    required this.rating,
    required this.imageAsset,
  });

  final String id;
  final String name;
  final String clinicName;
  final String specialty;
  final String city;
  final String address;
  final String phone;
  final String email;
  final String description;
  final String hours;
  final double rating;
  final String imageAsset;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'clinicName': clinicName,
    'specialty': specialty,
    'city': city,
    'address': address,
    'phone': phone,
    'email': email,
    'description': description,
    'hours': hours,
    'rating': rating,
    'imageAsset': imageAsset,
  };

  factory Veterinarian.fromJson(Map<String, dynamic> json) => Veterinarian(
    id: json['id'] as String,
    name: json['name'] as String,
    clinicName: json['clinicName'] as String,
    specialty: json['specialty'] as String,
    city: json['city'] as String,
    address: json['address'] as String,
    phone: json['phone'] as String,
    email: json['email'] as String,
    description: json['description'] as String,
    hours: json['hours'] as String,
    rating: (json['rating'] as num).toDouble(),
    imageAsset: json['imageAsset'] as String,
  );
}

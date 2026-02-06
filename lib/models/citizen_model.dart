/// Citizen model for storing citizen data
class Citizen {
  final String id;
  final String name;
  final String phoneNumber;
  final String address;
  final String status;

  Citizen({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.status,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'address': address,
      'status': status,
    };
  }

  /// Create from JSON
  factory Citizen.fromJson(Map<String, dynamic> json) {
    return Citizen(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      address: json['address'],
      status: json['status'],
    );
  }
}

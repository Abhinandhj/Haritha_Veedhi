/// Pickup model for storing pickup request data
class Pickup {
  final String id;
  final String citizenId;
  final String address;
  final DateTime requestDate;
  final String status;

  Pickup({
    required this.id,
    required this.citizenId,
    required this.address,
    required this.requestDate,
    required this.status,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'citizenId': citizenId,
      'address': address,
      'requestDate': requestDate.toIso8601String(),
      'status': status,
    };
  }

  /// Create from JSON
  factory Pickup.fromJson(Map<String, dynamic> json) {
    return Pickup(
      id: json['id'],
      citizenId: json['citizenId'],
      address: json['address'],
      requestDate: DateTime.parse(json['requestDate']),
      status: json['status'],
    );
  }
}

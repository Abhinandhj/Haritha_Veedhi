/// Worker model for storing worker data
class Worker {
  final String id;
  final String name;
  final String phoneNumber;
  final String assignedRoute;
  final bool isActive;

  Worker({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.assignedRoute,
    required this.isActive,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'assignedRoute': assignedRoute,
      'isActive': isActive,
    };
  }

  /// Create from JSON
  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      assignedRoute: json['assignedRoute'],
      isActive: json['isActive'],
    );
  }
}

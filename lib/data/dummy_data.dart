/// Dummy data for testing and development
class DummyData {
  static const List<Map<String, String>> dummyWorkers = [
    {
      'id': '1',
      'name': 'John Doe',
      'phoneNumber': '9876543210',
      'assignedRoute': 'Route 1',
      'isActive': 'true',
    },
    {
      'id': '2',
      'name': 'Jane Smith',
      'phoneNumber': '8765432109',
      'assignedRoute': 'Route 2',
      'isActive': 'true',
    },
  ];

  static const List<Map<String, String>> dummyCitizens = [
    {
      'id': '1',
      'name': 'Alice Johnson',
      'phoneNumber': '9123456789',
      'address': '123 Main St',
      'status': 'Active',
    },
    {
      'id': '2',
      'name': 'Bob Williams',
      'phoneNumber': '8123456789',
      'address': '456 Oak Ave',
      'status': 'Pending',
    },
  ];
}

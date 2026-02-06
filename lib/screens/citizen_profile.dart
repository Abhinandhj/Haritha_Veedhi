import 'package:flutter/material.dart';

class CitizenProfile extends StatelessWidget {
  final String name, phone, ward, address;

  const CitizenProfile({
    super.key,
    required this.name,
    required this.phone,
    required this.ward,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("My Profile"), backgroundColor: Colors.green),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            profileRow("Name", name),
            profileRow("Phone", phone),
            profileRow("Ward", ward),
            profileRow("Address", address),
          ],
        ),
      ),
    );
  }

  Widget profileRow(String title, String value) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value),
      leading: const Icon(Icons.person),
    );
  }
}

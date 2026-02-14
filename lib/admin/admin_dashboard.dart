import 'package:flutter/material.dart';
import '../screens/admin/search_citizen_house.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Dashboard")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Welcome Admin"),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SearchCitizenHousePage()),
                );
              },
              icon: const Icon(Icons.search),
              label: const Text("Search Citizen by House Number"),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerProfilePage extends StatelessWidget {
  final String workerId; // MUST be like: +919876543210

  const WorkerProfilePage({
    super.key,
    required this.workerId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("workers")
            .doc(workerId) // ✅ EXACT DOCUMENT ID
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Worker data not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          // ✅ NULL-SAFE & MATCHING YOUR DB
          final String name = data["name"] ?? "Not Available";
          final String phone = data["phone"] ?? "Not Available";
          final String wardId = data["ward_id"] ?? "Not Assigned";
          final String role = data["role"] ?? "Worker";
          final bool isActive = data["isactive"] ?? false;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 20),
                _infoTile("Name", name),
                _infoTile("Phone", phone),
                _infoTile("Ward ID", wardId),
                _infoTile("Role", role),
                _infoTile("Status", isActive ? "Active" : "Inactive"),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.info, color: Colors.green),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}

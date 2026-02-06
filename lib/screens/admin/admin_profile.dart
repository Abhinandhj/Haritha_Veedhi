import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProfilePage extends StatefulWidget {
  final String adminId; // plain phone (without +91)

  const AdminProfilePage({super.key, required this.adminId});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  Map<String, dynamic>? adminData;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadAdminProfile();
  }

  Future<void> loadAdminProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("admins")
          .doc(widget.adminId)
          .get();

      if (doc.exists) {
        setState(() {
          adminData = doc.data();
          loading = false;
        });
      } else {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Admin profile not found")),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Firestore Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (adminData == null) {
      return const Scaffold(
        body: Center(child: Text("No Profile Data")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Profile"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Colors.green,
              child: Icon(Icons.admin_panel_settings,
                  color: Colors.white, size: 50),
            ),
            const SizedBox(height: 20),
            profileTile("Name", adminData!['name'] ?? "Not set"),
            profileTile("Phone", adminData!['phone'] ?? "Not set"),
            profileTile("Ward", adminData!['ward_id']?.toString() ?? "Not set"),
            profileTile(
              "Status",
              adminData!['isactive'] == true ? "Active" : "Inactive",
            ),
            profileTile("Role", adminData!['role'] ?? "admin"),
          ],
        ),
      ),
    );
  }

  Widget profileTile(String title, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

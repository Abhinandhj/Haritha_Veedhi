import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminNotificationsPage extends StatelessWidget {
  const AdminNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Notifications")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("admin_notifications")
            .orderBy("time", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No notifications"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];

              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(data['title'] ?? ""),
                subtitle: Text(data['message'] ?? ""),
                trailing: data['read'] == true
                    ? const Icon(Icons.done, color: Colors.green)
                    : const Icon(Icons.circle, size: 10, color: Colors.red),
                onTap: () {
                  FirebaseFirestore.instance
                      .collection("admin_notifications")
                      .doc(data.id)
                      .update({"read": true});
                },
              );
            },
          );
        },
      ),
    );
  }
}

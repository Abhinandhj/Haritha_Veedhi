import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WorkerNotificationsPage extends StatelessWidget {
  final String workerId; // this must match "target" in Firestore
  final String workerUid;

  const WorkerNotificationsPage({
    super.key,
    required this.workerId,
    required this.workerUid,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("notifications")
            .where("target", isEqualTo: workerId)
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error loading notifications\n${snapshot.error}",
                textAlign: TextAlign.center,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No notifications"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final bool isRead = data['read'] == true;

              return Card(
                child: ListTile(
                  leading: Icon(
                    isRead
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: Colors.green,
                  ),
                  title: Text(data['title'] ?? ''),
                  subtitle: Text(data['message'] ?? ''),
                  trailing: isRead
                      ? null
                      : const Icon(Icons.circle, size: 10, color: Colors.red),
                  onTap: () async {
                    await doc.reference.update({'read': true});
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

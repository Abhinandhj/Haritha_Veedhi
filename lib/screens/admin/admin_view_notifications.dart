import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ViewNotifications extends StatelessWidget {
  final String role; // admin / worker / citizen
  final String userId; // phone or ID

  const ViewNotifications({
    super.key,
    required this.role,
    required this.userId,
  });

  Query getNotificationQuery() {
    final collection = FirebaseFirestore.instance.collection('notifications');

    if (role == 'admin') {
      // Admin receives all messages sent to admin
      return collection
          .where('targetRole', isEqualTo: 'admin')
          .orderBy('timestamp', descending: true);
    } else {
      // Citizen / Worker receive messages sent to their ID
      return collection
          .where('targetId', isEqualTo: userId)
          .orderBy('timestamp', descending: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getNotificationQuery().snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No notifications found",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              final String title = data['title'] ?? '';
              final String message = data['message'] ?? '';
              final String sender = data['sender'] ?? '';
              final Timestamp? time = data['timestamp'];

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.notifications_active,
                    color: Colors.green,
                  ),
                  title: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(message),
                      const SizedBox(height: 6),
                      Text(
                        "From: $sender",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                      if (time != null)
                        Text(
                          DateFormat('dd MMM yyyy, hh:mm a')
                              .format(time.toDate()),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

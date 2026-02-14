import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ViewNotificationsPage extends StatelessWidget {
  final String userId; // workerId OR adminId OR houseNo
  final String userRole; // citizen / worker / admin

  const ViewNotificationsPage({
    super.key,
    required this.userId,
    required this.userRole,
  });

  /// 🔥 STREAM BASED ON ROLE
  Stream<QuerySnapshot> getNotificationStream() {
    final ref = FirebaseFirestore.instance.collection('notification');

    // 👩 CITIZEN → filter using house number
    if (userRole == "citizen") {
      return ref
          .where('receiverRole', isEqualTo: 'citizen')
          .where('receiverId', isEqualTo: userId) // houseNo
          .orderBy('timestamp', descending: true)
          .snapshots();
    }

    // 👷 WORKER → filter using workerId
    else if (userRole == "worker") {
      return ref
          .where('receiverRole', isEqualTo: 'worker')
          .where('receiverId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .snapshots();
    }

    // 👑 ADMIN → all admin notifications
    else {
      return ref
          .where('receiverRole', isEqualTo: 'admin')
          .orderBy('timestamp', descending: true)
          .snapshots();
    }
  }

  /// 🔴 MARK AS READ
  Future<void> markAsRead(String docId) async {
    await FirebaseFirestore.instance
        .collection('notification')
        .doc(docId)
        .update({'isRead': true});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Notifications"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getNotificationStream(),
        builder: (context, snapshot) {
          /// ⏳ LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          /// ❌ ERROR
          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          /// 📭 EMPTY
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No notifications"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final Timestamp? timestamp = data['timestamp'];
              final bool isRead = data['isRead'] ?? false;

              return Card(
                color: isRead ? Colors.white : Colors.green.shade50,
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  onTap: () => markAsRead(doc.id),

                  /// 🔴 TITLE
                  title: Text(
                    data['title'] ?? 'No title',
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),

                  /// 🔵 MESSAGE + SENDER
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['message'] ?? ''),
                      const SizedBox(height: 5),
                      Text(
                        "From: ${data['senderRole']} (${data['senderId']})",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),

                  /// 🕒 TIME
                  trailing: timestamp == null
                      ? const Text("—")
                      : Text(
                          DateFormat('dd MMM\nhh:mm a')
                              .format(timestamp.toDate()),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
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

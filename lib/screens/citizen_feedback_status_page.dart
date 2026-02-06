import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'add_feedback_page.dart';

class CitizenFeedbackStatusPage extends StatelessWidget {
  final String citizenId;

  const CitizenFeedbackStatusPage({
    super.key,
    required this.citizenId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],

      appBar: AppBar(
        title: const Text("My Feedback & Reports"),
        backgroundColor: Colors.green,
      ),

      // ================= BODY =================
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('feedback_reports')
            .where('citizenId', isEqualTo: citizenId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Firestore error
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error loading data",
                style: TextStyle(color: Colors.red[700]),
              ),
            );
          }

          // 📭 No feedback
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No feedback submitted yet",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final feedbacks = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: feedbacks.length,
            itemBuilder: (context, index) {
              final data = feedbacks[index].data() as Map<String, dynamic>;

              // 🕒 Safe date handling
              DateTime date = DateTime.now();
              if (data['createdAt'] != null && data['createdAt'] is Timestamp) {
                date = (data['createdAt'] as Timestamp).toDate();
              }

              final formattedDate =
                  DateFormat('dd MMM yyyy, hh:mm a').format(date);

              final status = data['status'] ?? 'Submitted';
              final type = data['type'] ?? 'Feedback';
              final message = data['message'] ?? '';

              Color statusColor;
              switch (status) {
                case 'Resolved':
                  statusColor = Colors.green;
                  break;
                case 'Rejected':
                  statusColor = Colors.red;
                  break;
                default:
                  statusColor = Colors.orange;
              }

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.15),
                    child: Icon(Icons.feedback, color: statusColor),
                  ),
                  title: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      "$type • $formattedDate",
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  trailing: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),

      // ================= ADD FEEDBACK BUTTON =================
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddFeedbackPage(
                citizenId: citizenId,
                citizenName: '',
                ward: '',
              ),
            ),
          );
        },
      ),
    );
  }
}

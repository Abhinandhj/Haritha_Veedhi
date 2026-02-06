import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminFeedbackPage extends StatelessWidget {
  const AdminFeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Citizen Feedback & Reports")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('feedback_reports')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No reports"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;

              final ts = d['createdAt'] as Timestamp?;
              final date = ts != null
                  ? DateFormat('dd MMM yyyy').format(ts.toDate())
                  : '';

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text("${d['type']} - ${d['citizenName']}"),
                  subtitle: Text("${d['message']}\n$date"),
                  isThreeLine: true,
                  trailing: DropdownButton<String>(
                    value: d['status'],
                    items: const [
                      DropdownMenuItem(
                          value: 'Submitted', child: Text("Submitted")),
                      DropdownMenuItem(value: 'Seen', child: Text("Seen")),
                      DropdownMenuItem(
                          value: 'Resolved', child: Text("Resolved")),
                    ],
                    onChanged: (value) {
                      FirebaseFirestore.instance
                          .collection('feedback_reports')
                          .doc(docs[i].id)
                          .update({'status': value});
                    },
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

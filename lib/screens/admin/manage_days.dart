import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/confirmation_dialog.dart';

class ManageDaysPage extends StatefulWidget {
  const ManageDaysPage({super.key});

  @override
  State<ManageDaysPage> createState() => _ManageDaysPageState();
}

class _ManageDaysPageState extends State<ManageDaysPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Pickup Days"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pickup_day")
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No pickup days found"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;

              final ward = data['ward'] ?? '?';
              final area = data['area'] ?? '?';
              final day = data['day'] ?? '?';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(
                    "Ward: $ward, Area: $area",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Day: $day"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteDoc(id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deleteDoc(String docId) async {
    bool confirm = await showConfirmationDialog(
      context,
      "Delete Pickup Day?",
      "This action cannot be undone.",
    );

    if (confirm) {
      await FirebaseFirestore.instance
          .collection("pickup_day")
          .doc(docId)
          .delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Deleted successfully")));
      }
    }
  }
}

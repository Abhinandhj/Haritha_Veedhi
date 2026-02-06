import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewAllCitizensPage extends StatelessWidget {
  const ViewAllCitizensPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Citizens")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("citizens").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No citizens found"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(data['name'] ?? "No Name"),
                  subtitle: Text(data['phone'] ?? "No Phone"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

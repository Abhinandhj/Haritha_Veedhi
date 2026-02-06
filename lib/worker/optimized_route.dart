import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OptimizedRoutePage extends StatelessWidget {
  final String workerId;
  const OptimizedRoutePage({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Optimized Route")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("pickup_requests")
            .where("workerId", isEqualTo: workerId)
            .snapshots(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              return ListTile(
                title: Text(doc["citizenName"]),
                subtitle: Text("Ward: ${doc["ward"]}"),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TodayPickupsPage extends StatelessWidget {
  final String workerId;
  const TodayPickupsPage({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pickup Requests")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("pickup_requests")
            .where("status", isEqualTo: "pending")
            .snapshots(),
        builder: (_, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              return ListTile(
                title: Text(doc['citizenName']),
                subtitle: Text(doc['address']),
                trailing: ElevatedButton(
                  onPressed: () {
                    doc.reference
                        .update({"status": "accepted", "workerId": workerId});
                  },
                  child: const Text("Accept"),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

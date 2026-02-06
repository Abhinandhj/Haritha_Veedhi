import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CitizenFeedbackPage extends StatelessWidget {
  const CitizenFeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Citizen Feedback")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("feedback").snapshots(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              return ListTile(
                title: Text(doc["name"]),
                subtitle: Text(doc["message"]),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

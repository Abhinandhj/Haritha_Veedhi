import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UnpaidCitizensPage extends StatelessWidget {
  const UnpaidCitizensPage({super.key});

  Future<void> sendReminder(String phone) async {
    await FirebaseFirestore.instance.collection("admin_notifications").add({
      "title": "Payment Reminder",
      "message": "Citizen $phone has not completed payment.",
      "read": false,
      "time": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Unpaid Citizens")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("citizens")
            .where("paymentDone", isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("All citizens have paid ✅"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];
              final phone = data['phone'];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(data['name'] ?? "No Name"),
                  subtitle: Text(phone ?? "No Phone"),
                  trailing: IconButton(
                    icon: const Icon(Icons.send, color: Colors.blue),
                    onPressed: () async {
                      await sendReminder(phone);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("✅ Reminder sent to admin"),
                        ),
                      );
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

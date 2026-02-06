import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PickupRequestsPage extends StatelessWidget {
  final String citizenId;

  const PickupRequestsPage({
    super.key,
    required this.citizenId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Pickup Requests"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pickup_requests")
            .where("citizenId", isEqualTo: citizenId)
            .orderBy("requestedOn", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No pickup requests found"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final Timestamp ts = data['requestedOn'];
              final String formattedDate =
                  DateFormat('dd MMM yyyy, hh:mm a').format(ts.toDate());

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.delete, color: Colors.green),
                  title: Text(
                    "Pickup Day: ${data['pickupDay']}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Request Date: ${data['requestDate']}"),
                      const SizedBox(height: 4),
                      Text(
                        "Status: ${data['status']}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: data['status'] == "PENDING"
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ),
                      Text("Requested on: $formattedDate"),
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

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/confirmation_dialog.dart';

class UpdatePickupStatusPage extends StatelessWidget {
  final String workerId;

  const UpdatePickupStatusPage({super.key, required this.workerId});

  // Function to update status in Firestore
  Future<void> updateStatus(String pickupId, String newStatus, String workerId,
      BuildContext context) async {
    // Added context

    // Confirm Dialog
    bool confirm = await showConfirmationDialog(
      context,
      "Update Status",
      "Are you sure you want to mark this as $newStatus?",
    );

    if (!confirm) return;

    Map<String, dynamic> updateData = {
      'status': newStatus,
    };

    // 🟢 when worker clicks ASSIGN → store workerId
    if (newStatus == "ASSIGNED") {
      updateData['workerId'] = workerId;
    }

    await FirebaseFirestore.instance
        .collection('pickup_requests')
        .doc(pickupId)
        .update(updateData);

    // history collection (keep same)
    await FirebaseFirestore.instance.collection('pickup_status').add({
      'pickupId': pickupId,
      'workerId': workerId,
      'status': newStatus,
      'timestamp': FieldValue.serverTimestamp(),
    });

    print("✅ Updated: $newStatus for $pickupId by worker $workerId");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Pickup Status"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("pickup_requests").where(
            "status",
            whereIn: ["PENDING", "ASSIGNED", "on_the_way"]).snapshots(),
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
              final pickupId = doc.id;
              final status = data['status'] ?? 'PENDING';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  leading:
                      const Icon(Icons.local_shipping, color: Colors.green),
                  title: Text(
                    "Pickup Day: ${data['pickupDay'] ?? '-'}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Citizen ID: ${data['citizenId'] ?? '-'}",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          color: (status == 'PENDING')
                              ? Colors.orange
                              : Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (status == 'PENDING')
                        ElevatedButton(
                          onPressed: () => updateStatus(
                              pickupId, 'ASSIGNED', workerId, context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          child: const Text("Assign"),
                        ),
                      if (status == 'ASSIGNED' || status == 'on_the_way')
                        ElevatedButton(
                          onPressed: () => updateStatus(
                              pickupId, 'COLLECTED', workerId, context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: const Text("Collect"),
                        ),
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

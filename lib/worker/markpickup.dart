import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> markPickupCollected({
  required String pickupId,
  required BuildContext context,
}) async {
  try {
    await FirebaseFirestore.instance
        .collection("pickup_requests")
        .doc(pickupId)
        .update({"status": "collected"});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pickup marked as COLLECTED ✅")),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Update failed: $e")),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Future<void> requestPickup({
  required String citizenId,
  required String wardId,
  required BuildContext context,
}) async {
  try {
    final FirebaseFirestore fire = FirebaseFirestore.instance;
    final DateTime now = DateTime.now();

    // ✅ ALLOW ONLY ON MONDAY
    if (now.weekday != DateTime.monday) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pickup requests are allowed only on Mondays"),
        ),
      );
      return;
    }

    final String today = DateFormat('yyyy-MM-dd').format(now);

    // ✅ PREVENT DUPLICATE REQUEST ON SAME DAY
    final QuerySnapshot existing = await fire
        .collection('pickup_requests')
        .where('citizen_id', isEqualTo: citizenId)
        .where('request_date', isEqualTo: today)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pickup already requested today")),
      );
      return;
    }

    // ✅ CREATE PICKUP REQUEST
    await fire.collection('pickup_requests').add({
      "citizen_id": citizenId,
      "ward_id": wardId,
      "worker_id": null,
      "request_date": today,
      "pickup_requested": true,
      "status": "PENDING",
      "gps_location": null,
      "created_at": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pickup request sent successfully")),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error requesting pickup: $e")),
    );
  }
}

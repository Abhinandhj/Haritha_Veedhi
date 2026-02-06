import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PaymentPage extends StatelessWidget {
  final String citizenId;
  final int amount;

  const PaymentPage({super.key, required this.citizenId, required this.amount});

  @override
  Widget build(BuildContext context) {
    final currentMonth = DateFormat('MMMM-yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text("Make Payment")),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            try {
              await FirebaseFirestore.instance.collection("payments").add({
                "citizenId": citizenId,
                "amount": amount,
                "month": currentMonth,
                "mode_of_payment": "Online",
                "status": "Pending", // pending until admin verification
                "payment_date": Timestamp.now(),
                "added_by": "Citizen",
              });

              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Payment recorded. Awaiting verification")));

              Navigator.pop(context);
            } catch (e) {
              print("Error recording payment: $e");
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Failed to record payment")));
            }
          },
          child: Text("Pay ₹$amount Now"),
        ),
      ),
    );
  }
}

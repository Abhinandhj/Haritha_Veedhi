import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../utils/confirmation_dialog.dart';

class MonthlyPayment extends StatefulWidget {
  final String citizenId;

  const MonthlyPayment({
    super.key,
    required this.citizenId,
  });

  @override
  State<MonthlyPayment> createState() => _MonthlyPaymentState();
}

class _MonthlyPaymentState extends State<MonthlyPayment> {
  bool isLoading = false;

  String getCurrentMonthKey() {
    return DateFormat('MMMM-yyyy').format(DateTime.now());
  }

  Future<void> payNow(int amount) async {
    final firestore = FirebaseFirestore.instance;
    final monthKey = getCurrentMonthKey();
    final paymentDocId = "${widget.citizenId}_$monthKey";

    // Confirm Dialog
    bool confirm = await showConfirmationDialog(
      context,
      "Confirm Payment",
      "Are you sure you want to pay ₹$amount for $monthKey?",
    );

    if (!confirm) return;

    try {
      setState(() => isLoading = true);

      final paymentRef = firestore.collection('payments').doc(paymentDocId);
      final citizenRef = firestore.collection('citizens').doc(widget.citizenId);

      await firestore.runTransaction((transaction) async {
        final paymentSnap = await transaction.get(paymentRef);

        // ❌ BLOCK DUPLICATE PAYMENT
        if (paymentSnap.exists) {
          throw Exception("ALREADY_PAID");
        }

        // ✅ CREATE PAYMENT (ADMIN WILL VERIFY)
        transaction.set(paymentRef, {
          'citizenId': widget.citizenId,
          'amount': amount,
          'month': monthKey,

          // 🔑 ADMIN FLOW
          'status': 'Pending',
          'verifiedByAdmin': false,

          // 🔑 REQUIRED META
          'mode_of_payment': 'Online',
          'addedBy': 'Citizen',
          'payment_date': FieldValue.serverTimestamp(),
        });

        // ✅ UPDATE CITIZEN
        transaction.update(citizenRef, {
          'last_paid_month': monthKey,
        });
      });

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("✅ Payment submitted for admin verification"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      setState(() => isLoading = false);

      if (e.toString().contains("ALREADY_PAID")) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.orange,
            content: Text("⚠️ You already paid for this month"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("❌ Payment failed"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthKey = getCurrentMonthKey();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly Payment"),
        backgroundColor: Colors.green.shade700,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('citizens')
            .doc(widget.citizenId)
            .get(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data!.data() as Map<String, dynamic>;
          final int amount = data['monthlyFee'] ?? 100;

          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Month: $monthKey",
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  "Amount: ₹$amount",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: isLoading ? null : () => payNow(amount),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Pay ₹$amount"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

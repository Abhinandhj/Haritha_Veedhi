import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../utils/confirmation_dialog.dart';

class WorkerPaymentPage extends StatefulWidget {
  final String workerId;

  const WorkerPaymentPage({super.key, required this.workerId});

  @override
  State<WorkerPaymentPage> createState() => _WorkerPaymentPageState();
}

class _WorkerPaymentPageState extends State<WorkerPaymentPage> {
  final TextEditingController _citizenIdController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool isLoading = false;

  String getCurrentMonthKey() {
    return DateFormat('MMMM-yyyy').format(DateTime.now());
  }

  String formatPhone(String rawPhone) {
    rawPhone = rawPhone.trim();
    if (rawPhone.startsWith('+91')) return rawPhone;
    if (rawPhone.startsWith('0')) rawPhone = rawPhone.substring(1);
    return '+91$rawPhone';
  }

  Future<void> addCashPayment() async {
    final rawCitizenId = _citizenIdController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());

    if (rawCitizenId.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid details")),
      );
      return;
    }

    final formattedPhone = formatPhone(rawCitizenId);
    final currentMonth = getCurrentMonthKey();

    // Confirm Dialog
    bool confirm = await showConfirmationDialog(
      context,
      "Confirm Cash Payment",
      "Are you sure you want to add ₹$amount payment for $formattedPhone?",
    );

    if (!confirm) return;

    /// 🔐 MONTHLY HARD LOCK ID
    final paymentDocId = "${formattedPhone}_$currentMonth";

    final paymentRef =
        FirebaseFirestore.instance.collection("payments").doc(paymentDocId);

    setState(() => isLoading = true);

    try {
      /// ✅ ATOMIC TRANSACTION (NO DUPLICATES POSSIBLE)
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(paymentRef);

        if (snapshot.exists) {
          throw Exception("ALREADY_PAID");
        }

        transaction.set(paymentRef, {
          "citizenId": formattedPhone,
          "amount": amount,
          "month": currentMonth,
          "mode_of_payment": "Cash",
          "status": "Pending",
          "verified_by_admin": false,
          "added_by": "Worker",
          "workerId": widget.workerId,
          "payment_date": FieldValue.serverTimestamp(),
        });
      });

      /// ✅ UPDATE CITIZEN COLLECTION
      final citizenSnapshot = await FirebaseFirestore.instance
          .collection("citizen")
          .where("phone", isEqualTo: formattedPhone)
          .limit(1)
          .get();

      if (citizenSnapshot.docs.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection("citizen")
            .doc(citizenSnapshot.docs.first.id)
            .update({
          "payment_status": "Pending",
          "last_paid_month": currentMonth,
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("✅ Cash payment added successfully"),
        ),
      );

      _citizenIdController.clear();
      _amountController.clear();
    } catch (e) {
      String message = "❌ Failed to add payment";

      if (e.toString().contains("ALREADY_PAID")) {
        message = "⚠️ Payment already exists for this month";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.orange, content: Text(message)),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMonth = getCurrentMonthKey();

    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text("Add Cash Payment"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "Month: $currentMonth",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _citizenIdController,
              decoration: const InputDecoration(
                labelText: "Citizen Phone",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: addCashPayment,
                      child: const Text("Add Cash Payment"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

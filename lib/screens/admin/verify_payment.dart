import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../utils/confirmation_dialog.dart';

class AdminPaymentVerificationPage extends StatelessWidget {
  const AdminPaymentVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Verify Payments"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('payments')
            .where('status', isEqualTo: 'Pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No pending payments"));
          }

          final pendingPayments = snapshot.data!.docs;

          return ListView.builder(
            itemCount: pendingPayments.length,
            itemBuilder: (context, index) {
              final doc = pendingPayments[index];
              final data = doc.data() as Map<String, dynamic>;

              final Timestamp? ts = data['payment_date'];
              final DateTime date = ts != null ? ts.toDate() : DateTime.now();

              return Card(
                elevation: 4,
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(
                    "₹ ${data['amount']}  |  Citizen: ${data['citizenId']}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${data['mode_of_payment']} • "
                    "${DateFormat('dd MMM yyyy, hh:mm a').format(date)}\n"
                    "Added by: ${data['addedBy']}",
                  ),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () async {
                      try {
                        final citizenId = data['citizenId'];

                        // Confirm Dialog
                        bool confirm = await showConfirmationDialog(
                            context,
                            "Verify Payment",
                            "Are you sure you want to verify this payment for Citizen $citizenId?");

                        if (!confirm) return;

                        // ✅ VERIFY PAYMENT
                        await FirebaseFirestore.instance
                            .collection('payments')
                            .doc(doc.id)
                            .update({
                          "status": "Verified",
                          "verifiedByAdmin": true,
                          "verified_on": FieldValue.serverTimestamp(),
                        });

                        // ✅ UPDATE CITIZEN RECORD
                        await FirebaseFirestore.instance
                            .collection('citizens')
                            .doc(citizenId)
                            .update({
                          "payment_status": "Paid",
                          "last_paid_on": FieldValue.serverTimestamp(),
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("✅ Payment verified successfully"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("❌ Error: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text("Verify"),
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

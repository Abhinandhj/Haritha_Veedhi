import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PaymentHistoryPage extends StatelessWidget {
  final String citizenId;

  const PaymentHistoryPage({
    super.key,
    required this.citizenId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment History"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('payments')
            .where('citizenId', isEqualTo: citizenId)
            .snapshots(), // ❌ NO orderBy here

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading payments"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No payment history found"));
          }

          // ✅ SORT LOCALLY (SAFE)
          final payments = snapshot.data!.docs;

          payments.sort((a, b) {
            final aTime = a['payment_date'] as Timestamp?;
            final bTime = b['payment_date'] as Timestamp?;

            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;

            return bTime.compareTo(aTime);
          });

          return ListView.builder(
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final data = payments[index].data() as Map<String, dynamic>;

              final Timestamp? ts = data['payment_date'];
              final DateTime date = ts != null ? ts.toDate() : DateTime.now();

              final String status = data['status'] ?? 'Pending';

              Color color;
              IconData icon;

              switch (status) {
                case 'Verified':
                  color = Colors.green;
                  icon = Icons.verified;
                  break;
                case 'Rejected':
                  color = Colors.red;
                  icon = Icons.cancel;
                  break;
                default:
                  color = Colors.orange;
                  icon = Icons.hourglass_top;
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  leading: Icon(Icons.payment, color: color),
                  title: Text(
                    "₹ ${data['amount']}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Text(
                    "${data['mode_of_payment'] ?? 'Online'} • "
                    "${DateFormat('dd MMM yyyy, hh:mm a').format(date)}",
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color),
                      const SizedBox(height: 4),
                      Text(
                        status,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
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

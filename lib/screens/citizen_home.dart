import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:harithaveedhi/screens/live_worker_tracking_page.dart';
import 'package:intl/intl.dart';

import 'package:harithaveedhi/login_page.dart';
import 'package:harithaveedhi/screens/view_notifications_page.dart';
import 'package:harithaveedhi/screens/admin/send_notification.dart';
import 'package:harithaveedhi/screens/citizen_profile.dart';
import 'package:harithaveedhi/screens/citizen_feedback_status_page.dart';
import 'package:harithaveedhi/screens/payment_history.dart';
import 'package:harithaveedhi/screens/monthly_payment.dart';
import 'package:harithaveedhi/screens/settings.dart';

class CitizenHome extends StatelessWidget {
  final String citizenId;

  const CitizenHome({super.key, required this.citizenId});

  // --------------------------------------------------
  // FETCH CITIZEN DATA
  // --------------------------------------------------
  Future<Map<String, dynamic>> _getCitizen() async {
    final doc = await FirebaseFirestore.instance
        .collection('citizens')
        .doc(citizenId)
        .get();

    if (!doc.exists) return {};
    return doc.data()!;
  }

  // --------------------------------------------------
  // REQUEST PICKUP (ONLY ON MONDAY)
  // --------------------------------------------------
  Future<void> _requestPickup(
    BuildContext context,
    String pickupDay,
    String workerId,
  ) async {
    final fire = FirebaseFirestore.instance;
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final String docId = "${citizenId}_$todayDate";

    final docRef = fire.collection('pickup_requests').doc(docId);

    final existing = await docRef.get();
    if (existing.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pickup already requested today")),
      );
      return;
    }

    await docRef.set({
      'citizenId': citizenId,
      'pickupDay': pickupDay,
      'workerId': workerId,
      'status': 'PENDING',
      'requestDate': todayDate,
      'requestedOn': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pickup requested successfully")),
    );
  }

  String _todayName() {
    return DateFormat('EEEE').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: const Text("Citizen Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ViewNotificationsPage(userId: citizenId),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SendNotificationPage(
                    senderId: citizenId,
                    senderRole: 'citizen',
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _getCitizen(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          final String name = data['name'] ?? 'Citizen';
          final String ward = data['ward'] ?? '';
          final String address = data['address'] ?? '';
          final String pickupDay = data['pickupDay'] ?? 'Monday';
          final String workerId = data['workerId'] ?? '';

          final bool isPickupDay = _todayName() == 'Monday';
          final String todayDate =
              DateFormat('yyyy-MM-dd').format(DateTime.now());
          final String requestId = "${citizenId}_$todayDate";

          return SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, $name 👋",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
                Text(
                  "Ward $ward • $address",
                  style: TextStyle(color: Colors.green.shade700),
                ),

                const SizedBox(height: 14),

                // ================= WASTE COLLECTION =================
                Card(
                  color: Colors.green.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Waste Collection",
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text("🗓 Pickup Day: Monday"),
                        Text("📅 Today: ${_todayName()}"),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isPickupDay
                                ? () => _requestPickup(
                                      context,
                                      pickupDay,
                                      workerId,
                                    )
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              disabledBackgroundColor: Colors.grey.shade400,
                            ),
                            child: const Text("Request Pickup"),
                          ),
                        ),
                        const SizedBox(height: 10),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('pickup_requests')
                              .where('citizenId', isEqualTo: citizenId)
                              .where('requestDate', isEqualTo: todayDate)
                              .limit(1)
                              .snapshots(),
                          builder: (context, snapshot) {
                            final hasRequest = snapshot.hasData &&
                                snapshot.data!.docs.isNotEmpty;
                            final status = hasRequest
                                ? (snapshot.data!.docs.first.data()
                                    as Map<String, dynamic>)['status']
                                : "Not requested";

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Status: $status",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // 🔴 TRACK WORKER BUTTON
                                if (hasRequest)
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.location_on),
                                      label: const Text("Track Worker Live"),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                LiveWorkerTrackingPage(
                                                    requestId: requestId),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ================= DASHBOARD GRID =================
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 130,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  children: [
                    _tile(
                      icon: Icons.history,
                      label: "Payment History",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PaymentHistoryPage(citizenId: citizenId),
                          ),
                        );
                      },
                    ),
                    _tile(
                      icon: Icons.person,
                      label: "Profile",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CitizenProfile(
                              name: name,
                              phone: citizenId,
                              ward: ward,
                              address: address,
                            ),
                          ),
                        );
                      },
                    ),
                    _tile(
                      icon: Icons.feedback,
                      label: "Feedback",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CitizenFeedbackStatusPage(citizenId: citizenId),
                          ),
                        );
                      },
                    ),
                    _tile(
                      icon: Icons.settings,
                      label: "Settings",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // ================= PAY NOW BUTTON =================
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.currency_rupee),
                    label: const Text(
                      "Pay Monthly Fee",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MonthlyPayment(citizenId: citizenId),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.green.shade800),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.green.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

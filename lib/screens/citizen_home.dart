import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:harithaveedhi/screens/citizen_live_tracking_page.dart';
import 'package:harithaveedhi/worker/view_special_waste_page.dart';
import '../utils/confirmation_dialog.dart';
import 'package:intl/intl.dart';

import 'package:harithaveedhi/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:harithaveedhi/screens/view_notifications_page.dart';
import 'package:harithaveedhi/screens/admin/send_notification.dart';
import 'package:harithaveedhi/screens/citizen_profile.dart';
import 'package:harithaveedhi/screens/citizen_feedback_status_page.dart';
import 'package:harithaveedhi/screens/payment_history.dart';
import 'package:harithaveedhi/screens/monthly_payment.dart';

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
  // REQUEST PICKUP
  // --------------------------------------------------
  Future<void> _requestPickup(
    BuildContext context,
    String pickupDay,
    String assignedWorkerId,
    String houseNumber, // Added houseNumber
  ) async {
    final confirm = await showConfirmationDialog(
      context,
      "Request Pickup",
      "Are you sure you want to request a pickup for today?",
    );
    if (!confirm) return;

    final fire = FirebaseFirestore.instance;
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final String docId = "${citizenId}_$todayDate";

    final docRef = fire.collection('pickup_requests').doc(docId);

    try {
      final existing = await docRef.get();
      if (existing.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Request already sent for today")),
        );
        return;
      }

      await docRef.set({
        'citizenId': citizenId,
        'pickupDay': pickupDay,
        'requestDate': todayDate,
        'status': 'PENDING',
        'workerId': assignedWorkerId,
        'houseNumber': houseNumber, // ✅ Added houseNumber
        'requestedOn': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pickup requested successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to request pickup: $e")),
      );
    }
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
            onPressed: () async {
              // 🔥 fetch citizen document
              final doc = await FirebaseFirestore.instance
                  .collection('citizens')
                  .doc(citizenId)
                  .get();

              if (!doc.exists) return;

              // 🔥 get house number
              final houseNumber = doc.data()?['houseNumber'] ?? '';

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ViewNotificationsPage(
                    userId: houseNumber, // 🔥 house number used
                    userRole: "citizen",
                  ),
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
            onPressed: () async {
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('remember_phone');
                await prefs.remove('remember_role');
                await prefs.remove('remember_ts');
                await prefs.remove('remember_uid');
              } catch (e) {}
              try {
                await FirebaseAuth.instance.signOut();
              } catch (e) {}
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
          final String ward = (data['ward'] ?? '').toString().trim();
          final String address = data['address'] ?? '';

          final String todayDate =
              DateFormat('yyyy-MM-dd').format(DateTime.now());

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
                StreamBuilder<QuerySnapshot>(
                  // 1️⃣ Fetch PICKUP DAY
                  stream: FirebaseFirestore.instance
                      .collection('pickup_day')
                      .where('ward', isEqualTo: ward)
                      .snapshots(),
                  builder: (context, daySnap) {
                    String displayDay = "No schedule";
                    bool isDayFound = false;

                    if (daySnap.hasData && daySnap.data!.docs.isNotEmpty) {
                      try {
                        var match = daySnap.data!.docs.firstWhere((doc) {
                          var d = doc.data() as Map<String, dynamic>;
                          return (d['area'] ?? '')
                                  .toString()
                                  .trim()
                                  .toLowerCase() ==
                              (data['area'] ?? '')
                                  .toString()
                                  .trim()
                                  .toLowerCase();
                        });
                        displayDay = match['day'];
                        isDayFound = true;
                      } catch (e) {
                        displayDay = "No schedule for area";
                      }
                    }

                    return StreamBuilder<QuerySnapshot>(
                      // 2️⃣ Fetch WORKER ASSIGNMENT
                      stream: FirebaseFirestore.instance
                          .collection('pickup_assignments')
                          .where('ward', isEqualTo: ward)
                          .snapshots(),
                      builder: (context, assignSnap) {
                        String? assignedWorkerId;
                        bool isWorkerAssigned = false;

                        if (assignSnap.hasData &&
                            assignSnap.data!.docs.isNotEmpty) {
                          try {
                            var match = assignSnap.data!.docs.firstWhere((doc) {
                              var d = doc.data() as Map<String, dynamic>;
                              return (d['area'] ?? '')
                                      .toString()
                                      .trim()
                                      .toLowerCase() ==
                                  (data['area'] ?? '')
                                      .toString()
                                      .trim()
                                      .toLowerCase();
                            });
                            assignedWorkerId = match['workerId'];
                            isWorkerAssigned = true;
                          } catch (e) {
                            // No worker assigned
                          }
                        }

                        // Check if today matches pickup day
                        bool isToday = displayDay.toLowerCase() ==
                            _todayName().toLowerCase();
                        bool canRequest =
                            isDayFound && isToday && isWorkerAssigned;

                        return Card(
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
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                    "🗓 Pickup Day: $displayDay"), // Always shown
                                Text("📅 Today: ${_todayName()}"),
                                if (!isWorkerAssigned)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      "⚠️ Worker not assigned yet",
                                      style: TextStyle(
                                          color: Colors.orange.shade800,
                                          fontSize: 12),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: canRequest
                                        ? () => _requestPickup(
                                              context,
                                              displayDay,
                                              assignedWorkerId!,
                                              data['houseNumber'] ??
                                                  '', // Pass houseNumber
                                            )
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      disabledBackgroundColor:
                                          Colors.grey.shade400,
                                    ),
                                    child: Text(isWorkerAssigned
                                        ? "Request Pickup"
                                        : "Worker Not Assigned"),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('pickup_requests')
                                      .where('citizenId', isEqualTo: citizenId)
                                      .where('requestDate',
                                          isEqualTo: todayDate)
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                              icon:
                                                  const Icon(Icons.location_on),
                                              label: const Text(
                                                  "Track Worker Live"),
                                              onPressed: () async {
                                                // 🔥 Get active collection doc using citizenId
                                                final active =
                                                    await FirebaseFirestore
                                                        .instance
                                                        .collection(
                                                            'pickup_requests')
                                                        .where('citizenId',
                                                            isEqualTo:
                                                                citizenId)
                                                        .where('isLive',
                                                            isEqualTo: true)
                                                        .limit(1)
                                                        .get();

                                                if (active.docs.isEmpty) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          "Worker not started tracking yet"),
                                                    ),
                                                  );
                                                  return;
                                                }

                                                final docId =
                                                    active.docs.first.id;

                                                // Navigate to live tracking page
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        CitizenLiveTrackingPage(
                                                      requestId: docId,
                                                    ),
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10),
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
                        );
                      },
                    );
                  },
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
                              houseNumber:
                                  data['houseNumber'] ?? '', // Pass houseNumber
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
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("special_waste_schedule")
                          .doc(DateTime.now().month.toString())
                          .snapshots(),
                      builder: (context, wasteSnap) {
                        String subtitle = "View Schedule";
                        if (wasteSnap.hasData && wasteSnap.data!.exists) {
                          var wasteData =
                              wasteSnap.data!.data() as Map<String, dynamic>;
                          subtitle = wasteData['wasteType'] ?? "View Schedule";
                        }
                        return _tile(
                          icon: Icons.recycling,
                          label: "Special Waste",
                          subtitle: subtitle,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ViewSpecialWastePage(),
                              ),
                            );
                          },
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
    String? subtitle,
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
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.green.shade900,
              ),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 8, right: 8),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

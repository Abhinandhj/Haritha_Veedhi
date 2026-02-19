import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:harithaveedhi/screens/citizen_live_tracking_page.dart';
import 'package:harithaveedhi/worker/view_special_waste_page.dart';
import '../utils/confirmation_dialog.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harithaveedhi/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:harithaveedhi/screens/view_notifications_page.dart';
import 'package:harithaveedhi/screens/admin/send_notification.dart';
import 'package:harithaveedhi/screens/citizen_profile.dart';
import 'package:harithaveedhi/screens/citizen_feedback_status_page.dart';
import 'package:harithaveedhi/screens/payment_history.dart';
import 'package:harithaveedhi/screens/monthly_payment.dart';

class CitizenHome extends StatefulWidget {
  final String citizenId;

  const CitizenHome({super.key, required this.citizenId});

  @override
  State<CitizenHome> createState() => _CitizenHomeState();
}

class _CitizenHomeState extends State<CitizenHome> {
  bool remindersEnabled = true;

  @override
  void initState() {
    super.initState();
    _checkReminders();
  }

  Future<void> _checkReminders() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      remindersEnabled = prefs.getBool('pickup_reminders') ?? true;
    });
  }

  Future<Map<String, dynamic>> _getCitizen() async {
    final doc = await FirebaseFirestore.instance
        .collection('citizens')
        .doc(widget.citizenId)
        .get();

    if (!doc.exists) return {};
    return doc.data()!;
  }

  Future<void> _requestPickup(
    BuildContext context,
    String pickupDay,
    String assignedWorkerId,
    String houseNumber,
  ) async {
    final confirm = await showConfirmationDialog(
      context,
      "Request Pickup",
      "Are you sure you want to request a pickup for today?",
    );
    if (!confirm) return;

    final fire = FirebaseFirestore.instance;
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final String docId = "${widget.citizenId}_$todayDate";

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
        'citizenId': widget.citizenId,
        'pickupDay': pickupDay,
        'requestDate': todayDate,
        'status': 'PENDING',
        'workerId': assignedWorkerId,
        'houseNumber': houseNumber,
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
    return FutureBuilder<Map<String, dynamic>>(
      future: _getCitizen(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final data = snapshot.data!;
        final String name = data['name'] ?? 'Citizen';
        final String ward = (data['ward'] ?? '').toString().trim();
        final String address = data['address'] ?? '';
        final String area = (data['area'] ?? '').toString().trim();
        final String todayDate =
            DateFormat('yyyy-MM-dd').format(DateTime.now());

        // 🔥 get house number
        final houseNumber = doc.data()?['houseNumber'] ?? '';

        return Scaffold(
          backgroundColor: Colors.green[50],
          appBar: AppBar(
            title: const Text("Citizen Home"),
            backgroundColor: Colors.green,
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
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
          body: SingleChildScrollView(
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
        return Scaffold(
          backgroundColor: const Color(0xFFF9FBFA),
          body: CustomScrollView(
            slivers: [
              // ================= CUSTOM MODERN APP BAR =================
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                backgroundColor: Colors.green[700],
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.green[800]!, Colors.green[600]!],
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              child:
                                  const Icon(Icons.person, color: Colors.white),
>>>>>>> new-interface
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hello, $name",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Ward $ward • $area",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _headerAction(Icons.logout, () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const LoginPage()),
                                (_) => false,
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  _headerAction(Icons.notifications_outlined, () async {
                    final houseNumber = data['houseNumber'] ?? '';
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ViewNotificationsPage(
                          userId: houseNumber,
                          userRole: "citizen",
                        ),
                      ),
                    );
                  }),
                  _headerAction(Icons.send_outlined, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SendNotificationPage(
                          senderId: widget.citizenId,
                          senderRole: 'citizen',
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                ],
              ),

              // ================= CONTENT =================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔔 DYNAMIC PICKUP NOTIFICATION BANNER
                      _buildPickupBanner(ward, area),

                      const SizedBox(height: 10),

                      // ================= SECTION: STATUS =================
                      _buildSectionTitle("Waste Collection Status"),
                      const SizedBox(height: 12),
                      _buildCollectionCard(
                          ward, area, todayDate, widget.citizenId, data),

                      const SizedBox(height: 24),

                      // ================= SECTION: QUICK ACTIONS =================
                      _buildSectionTitle("Quick Services"),
                      const SizedBox(height: 12),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.1,
                        children: [
                          _serviceCard(
                            context,
                            "Profile",
                            "Manage account",
                            Icons.person_outline,
                            Colors.blue[50]!,
                            Colors.blue[700]!,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CitizenProfile(
                                    name: name,
                                    phone: widget.citizenId,
                                    ward: ward,
                                    address: address,
                                    houseNumber: data['houseNumber'] ?? '',
                                  ),
                                ),
                              ).then((_) => _checkReminders());
                            },
                          ),
                          _serviceCard(
                            context,
                            "History",
                            "Payment logs",
                            Icons.history,
                            Colors.orange[50]!,
                            Colors.orange[700]!,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PaymentHistoryPage(
                                      citizenId: widget.citizenId),
                                ),
                              );
                            },
                          ),
                          _serviceCard(
                            context,
                            "Feedback",
                            "Report issues",
                            Icons.chat_bubble_outline,
                            Colors.purple[50]!,
                            Colors.purple[700]!,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CitizenFeedbackStatusPage(
                                      citizenId: widget.citizenId),
                                ),
                              );
                            },
                          ),
                          _buildSpecialWasteServiceTile(context),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // ================= PAY NOW BUTTON =================
                      Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => MonthlyPayment(
                                      citizenId: widget.citizenId)),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.currency_rupee),
                              SizedBox(width: 8),
                              Text(
                                "Pay Monthly Fee",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _headerAction(IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
        splashRadius: 24,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildPickupBanner(String ward, String area) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pickup_day')
          .where('ward', isEqualTo: ward)
          .snapshots(),
      builder: (context, daySnap) {
        if (daySnap.hasData && remindersEnabled) {
          try {
            var match = daySnap.data!.docs.firstWhere((doc) {
              var d = doc.data() as Map<String, dynamic>;
              return (d['area'] ?? '').toString().trim().toLowerCase() ==
                  area.toLowerCase();
            });

            String pickupDay = match['day'];
            if (pickupDay.toLowerCase() == _todayName().toLowerCase()) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber[400]!, Colors.amber[600]!],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        top: -10,
                        child: Icon(Icons.warning_amber_rounded,
                            size: 100, color: Colors.white.withOpacity(0.2)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const Icon(Icons.notification_important,
                                color: Colors.white, size: 36),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Pickup Today!",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Colors.white),
                                  ),
                                  Text(
                                    "Waste collection is scheduled for today. Keep your bins ready!",
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          } catch (e) {}
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCollectionCard(String ward, String area, String todayDate,
      String citizenId, Map<String, dynamic> citizenData) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pickup_day')
          .where('ward', isEqualTo: ward)
          .snapshots(),
      builder: (context, daySnap) {
        String displayDay = "No schedule";
        bool isToday = false;

        if (daySnap.hasData && daySnap.data!.docs.isNotEmpty) {
          try {
            var match = daySnap.data!.docs.firstWhere((doc) {
              var d = doc.data() as Map<String, dynamic>;
              return (d['area'] ?? '').toString().trim().toLowerCase() ==
                  area.toLowerCase();
            });
            displayDay = match['day'];
            isToday = displayDay.toLowerCase() == _todayName().toLowerCase();
          } catch (e) {
            displayDay = "Not set";
          }
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  _statusIndicator(isToday ? Colors.green : Colors.grey[300]!),
                  const SizedBox(width: 12),
                  const Text("Weekly Schedule:",
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(displayDay,
                        style: TextStyle(
                            color: Colors.green[700],
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ],
              ),
              const Divider(height: 32),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('pickup_assignments')
                    .where('ward', isEqualTo: ward)
                    .snapshots(),
                builder: (context, assignSnap) {
                  String? assignedWorkerId;
                  bool isWorkerAssigned = false;

                  if (assignSnap.hasData && assignSnap.data!.docs.isNotEmpty) {
                    try {
                      var match = assignSnap.data!.docs.firstWhere((doc) {
                        var d = doc.data() as Map<String, dynamic>;
                        return (d['area'] ?? '')
                                .toString()
                                .trim()
                                .toLowerCase() ==
                            area.toLowerCase();
                      });
                      assignedWorkerId = match['workerId'];
                      isWorkerAssigned = true;
                    } catch (e) {}
                  }

                  bool canRequest = isToday && isWorkerAssigned;

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('pickup_requests')
                        .where('citizenId', isEqualTo: citizenId)
                        .where('requestDate', isEqualTo: todayDate)
                        .limit(1)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final hasRequest =
                          snapshot.hasData && snapshot.data!.docs.isNotEmpty;
                      final String status = hasRequest
                          ? (snapshot.data!.docs.first.data()
                              as Map<String, dynamic>)['status']
                          : "Idle";

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _infoBlock(
                                  "Today", _todayName(), Icons.calendar_today),
                              _infoBlock("Status", status, Icons.info_outline),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (hasRequest)
                            _buildLiveTrackingButton(citizenId)
                          else
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: canRequest
                                    ? () => _requestPickup(
                                        context,
                                        displayDay,
                                        assignedWorkerId!,
                                        citizenData['houseNumber'] ?? '')
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green[700],
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: Colors.grey[100],
                                  disabledForegroundColor: Colors.grey[400],
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: Text(
                                  isWorkerAssigned
                                      ? "Request Waste Pickup"
                                      : "Worker Not Assigned",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statusIndicator(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _infoBlock(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.grey[500]),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildLiveTrackingButton(String citizenId) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient:
            LinearGradient(colors: [Colors.blue[600]!, Colors.blue[400]!]),
      ),
      child: ElevatedButton.icon(
        icon: const Icon(Icons.location_on, size: 20),
        label: const Text("Track Worker Live",
            style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () async {
          final active = await FirebaseFirestore.instance
              .collection('pickup_requests')
              .where('citizenId', isEqualTo: citizenId)
              .where('isLive', isEqualTo: true)
              .limit(1)
              .get();

          if (active.docs.isEmpty) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Worker hasn't started movement yet")));
            }
            return;
          }

          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      CitizenLiveTrackingPage(requestId: active.docs.first.id)),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _serviceCard(BuildContext context, String title, String subtitle,
      IconData icon, Color bgColor, Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: bgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialWasteServiceTile(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("special_waste_schedule")
          .doc(DateTime.now().month.toString())
          .snapshots(),
      builder: (context, wasteSnap) {
        String subtitle = "View Schedule";
        if (wasteSnap.hasData && wasteSnap.data!.exists) {
          var wasteData = wasteSnap.data!.data() as Map<String, dynamic>;
          subtitle = wasteData['wasteType'] ?? "View Schedule";
        }
        return _serviceCard(
          context,
          "Special Waste",
          subtitle,
          Icons.recycling,
          Colors.green[50]!,
          Colors.green[700]!,
          () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ViewSpecialWastePage()));
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'package:harithaveedhi/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:harithaveedhi/screens/admin/payments.dart';
import 'package:harithaveedhi/screens/admin/search_citizen_house.dart';
import 'package:harithaveedhi/screens/admin/send_notification.dart';
import 'package:harithaveedhi/worker/pickup_requests_page.dart';

import 'package:harithaveedhi/worker/send_notification_worker.dart';
import 'package:harithaveedhi/screens/view_notifications_page.dart';
import 'package:harithaveedhi/worker/cash_payment.dart';
import 'package:harithaveedhi/worker/today_pickups.dart';
import 'package:harithaveedhi/worker/view_special_waste_page.dart';
import 'package:harithaveedhi/worker/worker_settings_page.dart';
import 'package:harithaveedhi/worker/worker_live_tracking_page.dart';

import 'add_citizen.dart';
import 'worker_profile.dart';
import 'assigned_pickups_page.dart';

class WorkerHome extends StatefulWidget {
  final String workerId;
  final String workerUid;

  const WorkerHome(
      {super.key, required this.workerId, required this.workerUid});

  @override
  State<WorkerHome> createState() => _WorkerHomeState();
}

class _WorkerHomeState extends State<WorkerHome> {
  @override
  Widget build(BuildContext context) {
    final List<_ActionItem> actions = [
      _ActionItem("Add Citizen", Icons.person_add_rounded,
          const AddCitizenPage(), Colors.blue),
      _ActionItem("Pickup Requests", Icons.local_shipping_rounded,
          WorkerPickupRequestsPage(workerId: widget.workerId), Colors.orange),
      _ActionItem("Work Map", Icons.map_rounded,
          WorkerAssignedPickupsPage(workerId: widget.workerId), Colors.indigo),
      _ActionItem("Cash Payment", Icons.payments_rounded,
          WorkerPaymentPage(workerId: widget.workerId), Colors.green),
      _ActionItem("Payment List", Icons.list_alt_rounded,
          const CitizenPaymentListPage(), Colors.teal),
      _ActionItem("My Profile", Icons.account_box_rounded,
          WorkerProfilePage(workerId: widget.workerId), Colors.purple),
      _ActionItem("Search House", Icons.search_rounded,
          const SearchCitizenHousePage(), Colors.amber),
      _ActionItem("Special Waste", Icons.recycling_rounded,
          const ViewSpecialWastePage(), Colors.green),
      _ActionItem("Settings", Icons.settings_rounded,
          const WorkerSettingsPage(), Colors.grey),
    ];

    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: const Text("Worker Dashboard"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SendNotificationPage(
                  senderId: widget.workerId,
                  senderRole: "worker",
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ViewNotificationsPage(
                  userId: widget.workerId,
                  userRole: "worker",
                ),
              ),
            ),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔴 LIVE TRACK CARD
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.green.shade100,
                        child: Icon(
                          Icons.share_location,
                          color: Colors.green,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Live Collection Tracking",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text(
                              "Share your live route with citizens",
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkerLiveTrackingPage(
                                workerId: widget.workerId,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text("OPEN"),
                      ),
                    ],
      backgroundColor: const Color(0xFFF7F9F8),
      body: CustomScrollView(
        slivers: [
          // ================= WORKER APP BAR =================
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.green[800],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("Worker Hub",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green[900]!, Colors.green[700]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
>>>>>>> new-interface
                  ),
                ),
              ),
            ),
            actions: [
              _topAction(Icons.send_rounded, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SendNotificationPage(
                        senderId: widget.workerId, senderRole: "worker"),
                  ),
                );
              }),
              _topAction(Icons.notifications_rounded, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ViewNotificationsPage(
                        userId: widget.workerId, userRole: "worker"),
                  ),
                );
              }),
              _topAction(Icons.logout_rounded, () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (_) => false,
                );
              }),
              const SizedBox(width: 8),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ================= LIVE TRACKING SECTION =================
                  _sectionTitle("Current Operations"),
                  const SizedBox(height: 12),
                  _buildLiveTrackingCard(),

                  const SizedBox(height: 24),

                  // ================= ACTIONS GRID =================
                  _sectionTitle("Field Actions"),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: actions.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (context, index) {
                      final item = actions[index];

                      if (item.title == "Special Waste") {
                        return _buildSpecialWasteTile(context, item);
                      }

                      return _workerActionCard(context, item.title, item.icon,
                          item.color, item.page);
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topAction(IconData icon, VoidCallback onTap) {
    return IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 22),
        splashRadius: 24);
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.green[800],
          letterSpacing: 0.8),
    );
  }

  Widget _buildLiveTrackingCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -15,
              child: Icon(Icons.share_location,
                  size: 100, color: Colors.green[50]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.green[50], shape: BoxShape.circle),
                    child: Icon(Icons.my_location,
                        color: Colors.green[700], size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Live Collection Tracking",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(
                            "Share your location with citizens while on transit",
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => WorkerLiveTrackingPage(
                                workerId: widget.workerId)),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text("START"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _workerActionCard(BuildContext context, String title, IconData icon,
      Color color, Widget page) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      borderRadius: BorderRadius.circular(20),
      child: Container(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialWasteTile(BuildContext context, _ActionItem item) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("special_waste_schedule")
          .doc(DateTime.now().month.toString())
          .snapshots(),
      builder: (context, snap) {
        String title = "Special Waste";
        if (snap.hasData && snap.data!.exists) {
          var d = snap.data!.data() as Map<String, dynamic>;
          String type = d['wasteType'] ?? "";
          if (type.isNotEmpty) {
            title = "Special Waste\n($type)";
          }
        }
        return _workerActionCard(
            context, title, item.icon, item.color, item.page);
      },
    );
  }
}

class _ActionItem {
  final String title;
  final IconData icon;
  final Widget page;
  final Color color;

  _ActionItem(this.title, this.icon, this.page, this.color);
}

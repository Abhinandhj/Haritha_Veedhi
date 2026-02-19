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
import 'package:harithaveedhi/worker/worker_live_tracking_page.dart'; // Import added
import 'package:harithaveedhi/screens/admin/unpaid_citizens.dart';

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
  // Removed inline tracking state (isLive, positionStream)

  @override
  Widget build(BuildContext context) {
    final List<_ActionItem> actions = [
      _ActionItem("Add Citizen", Icons.person_add, const AddCitizenPage()),
      _ActionItem("Pickup Requests", Icons.local_shipping,
          WorkerPickupRequestsPage(workerId: widget.workerId)),
      _ActionItem("Assigned Pickups", Icons.map,
          WorkerAssignedPickupsPage(workerId: widget.workerId)),
      _ActionItem("Cash Payment", Icons.check_circle,
          WorkerPaymentPage(workerId: widget.workerId)),
      _ActionItem(
          "Payment List", Icons.list_alt, const CitizenPaymentListPage()),
      _ActionItem("My Profile", Icons.account_circle,
          WorkerProfilePage(workerId: widget.workerId)),
      _ActionItem("Search house", Icons.search, const SearchCitizenHousePage()),
      _ActionItem(
          "Monthly\nWaste", Icons.recycling, const ViewSpecialWastePage()),
      _ActionItem(
        "Settings",
        Icons.settings,
        const WorkerSettingsPage(),
      ),
      _ActionItem(
        "Unpaid Citizens",
        Icons.warning,
        const UnpaidCitizensPage(),
      ),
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
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Text("Worker Actions",
                  style: TextStyle(fontWeight: FontWeight.bold)),

              const SizedBox(height: 8),

              /// 🧱 GUARANTEED SCROLLABLE GRID
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: actions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final item = actions[index];

                  // Wrap Special Waste tile with StreamBuilder for dynamic type display
                  if (item.title.contains("Monthly") ||
                      item.icon == Icons.recycling) {
                    return StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("special_waste_schedule")
                          .doc(DateTime.now().month.toString())
                          .snapshots(),
                      builder: (context, snap) {
                        String dynamicTitle = "Special Waste";
                        if (snap.hasData && snap.data!.exists) {
                          var d = snap.data!.data() as Map<String, dynamic>;
                          String type = d['wasteType'] ?? "";
                          if (type.isNotEmpty) {
                            dynamicTitle = "Special Waste\n($type)";
                          }
                        }
                        return _buildTile(
                            context, dynamicTitle, item.icon, item.page);
                      },
                    );
                  }

                  return _buildTile(context, item.title, item.icon, item.page);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile(
      BuildContext context, String title, IconData icon, Widget page) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 26,
                color: Colors.green,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 🧠 CLEAN DATA HOLDER
class _ActionItem {
  final String title;
  final IconData icon;
  final Widget page;

  _ActionItem(this.title, this.icon, this.page);
}

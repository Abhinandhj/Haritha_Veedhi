import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'package:harithaveedhi/login_page.dart';
import 'package:harithaveedhi/screens/admin/payments.dart';
import 'package:harithaveedhi/worker/pickup_requests_page.dart';

import 'package:harithaveedhi/worker/send_notification_worker.dart';

import 'package:harithaveedhi/screens/view_notifications_page.dart';
import 'package:harithaveedhi/worker/cash_payment.dart';
import 'package:harithaveedhi/worker/today_pickups.dart';
import 'package:harithaveedhi/worker/update_pickup_status_page.dart';
import 'package:harithaveedhi/worker/worker_settings_page.dart';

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
  bool isLive = false;
  StreamSubscription<Position>? positionStream;

  /// 🔴 START LIVE TRACKING
  Future<void> startLiveTracking() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    setState(() => isLive = true);

    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((position) {
      FirebaseFirestore.instance
          .collection('live_tracking')
          .doc(widget.workerId)
          .set({
        'lat': position.latitude,
        'lng': position.longitude,
        'isLive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// ⛔ STOP LIVE TRACKING
  Future<void> stopLiveTracking() async {
    await positionStream?.cancel();

    await FirebaseFirestore.instance
        .collection('live_tracking')
        .doc(widget.workerId)
        .update({'isLive': false});

    setState(() => isLive = false);
  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<_ActionItem> actions = [
      _ActionItem("Add Citizen", Icons.person_add, const AddCitizenPage()),
      _ActionItem("Pickup Requests", Icons.local_shipping,
          WorkerPickupRequestsPage(workerId: widget.workerId)),
      _ActionItem("Assigned Pickups", Icons.map,
          WorkerAssignedPickupsPage(workerId: widget.workerId)),
      _ActionItem("Update Pickup Status", Icons.fact_check,
          UpdatePickupStatusPage(workerId: widget.workerId)),
      _ActionItem("Cash Payment", Icons.check_circle,
          WorkerPaymentPage(workerId: widget.workerId)),
      _ActionItem(
          "Payment List", Icons.list_alt, const CitizenPaymentListPage()),
      _ActionItem("My Profile", Icons.account_circle,
          WorkerProfilePage(workerId: widget.workerId)),
      _ActionItem(
        "Settings",
        Icons.settings,
        const WorkerSettingsPage(),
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
                builder: (_) =>
                    WorkerSendNotificationPage(workerId: widget.workerId),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ViewNotificationsPage(
                  userId: widget.workerId, // ✅ FIXED
                ),
              ),
            ),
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
      body: Padding(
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
                      onPressed: isLive ? stopLiveTracking : startLiveTracking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLive ? Colors.red : Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(isLive ? "STOP" : "START"),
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
            Expanded(
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: actions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.25, // ⭐ MORE COMPACT
                ),
                itemBuilder: (context, index) {
                  final item = actions[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => item.page),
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
                              item.icon,
                              size: 26, // 🔽 smaller icon
                              color: Colors.green,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11, // 🔽 smaller text
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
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

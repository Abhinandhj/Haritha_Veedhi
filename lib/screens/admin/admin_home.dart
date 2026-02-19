import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:harithaveedhi/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:harithaveedhi/screens/admin/admin_feedback_page.dart';
import 'package:harithaveedhi/screens/admin/admin_waste_schedule_page.dart';
import 'package:harithaveedhi/screens/admin/view_assignments_page.dart';
import 'send_notification.dart';
import 'package:harithaveedhi/screens/view_notifications_page.dart';

import 'add_worker.dart';
import 'verify_payment.dart';

import 'admin_profile.dart';

import 'citizen_list.dart';
import 'worker_list.dart';
import 'payments.dart';
import 'unpaid_citizens.dart';

// ✅ NEW PAGES

import 'assign_pickup_page.dart';
import 'search_citizen_house.dart';
import 'add_pickup_day.dart'; // ✅ CHANGED
import 'manage_days.dart'; // ✅ CHANGED
import 'admin_settings_page.dart';

class AdminDashboard extends StatefulWidget {
  final String adminId;

  const AdminDashboard({super.key, required this.adminId});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String? adminName;
  bool loading = true;
  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    loadAdminName(); // ✅ THIS WAS MISSING
    listenToNotifications();
  }

  // ================= LOAD ADMIN =================
  Future<void> loadAdminName() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("admins") // ✅ Consistent with login
          .doc(widget.adminId)
          .get();

      if (doc.exists && doc.data()?['name'] != null) {
        setState(() {
          adminName = doc['name'];
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Firestore Error: $e")),
      );
    }
  }

  // ================= NOTIFICATIONS =================
  void listenToNotifications() {
    FirebaseFirestore.instance
        .collection('notification')
        .where('receiverId', isEqualTo: widget.adminId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
      setState(() {
        unreadCount = snapshot.docs.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.green[50],

      // ================= APP BAR =================
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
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
                (route) => false,
              );
            },
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ViewNotificationsPage(
                              userId: "admin",
                              userRole: "admin",
                            )),
                  );
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Welcome, ${adminName ?? "Admin"}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.85,
                children: [
                  _card(context, "Add\nWorker", Icons.person_add,
                      AddWorkerPage()),
                  _card(context, "Verify\nPayments", Icons.payment,
                      AdminPaymentVerificationPage()),
                  _card(
                    context,
                    "Send\nNotification",
                    Icons.notifications,
                    SendNotificationPage(
                      senderId: widget.adminId, // ✅ pass admin ID
                      senderRole: 'admin', // ✅ admin role
                    ),
                  ),
                  _card(context, "View\nFeedbacks", Icons.feedback,
                      const AdminFeedbackPage()),
                  _card(context, "Assign\nPickup", Icons.assignment,
                      const AssignPickupPage()),
                  _card(
                    context,
                    "View\nAssignments",
                    Icons.list_alt,
                    const ViewPickupAssignmentsPage(),
                  ),
                  _card(context, "Profile", Icons.admin_panel_settings,
                      AdminProfilePage(adminId: widget.adminId)),
                  _card(context, "All\nCitizens", Icons.people,
                      const ViewAllCitizensPage()),
                  _card(context, "All\nWorkers", Icons.badge,
                      const ViewAllWorkersPage()),
                  _card(context, "Payment\nList", Icons.list_alt,
                      const CitizenPaymentListPage()),
                  _card(context, "Unpaid\nCitizens", Icons.warning,
                      const UnpaidCitizensPage()),
                  _card(context, "Search\nHouse", Icons.search,
                      const SearchCitizenHousePage()),
                  _card(context, "Add\nDay", Icons.calendar_month,
                      const AddPickupDayPage()),
                  _card(context, "Manage\nDays", Icons.edit_calendar,
                      const ManageDaysPage()),
                  _card(
                    context,
                    "Special\nWaste",
                    Icons.recycling, // best icon
                    const AdminWasteSchedulePage(),
                  ),
                  _card(
                    context,
                    "Settings",
                    Icons.settings,
                    AdminSettingsPage(adminId: widget.adminId),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget _card(BuildContext context, String title, IconData icon, Widget page) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: Colors.green),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

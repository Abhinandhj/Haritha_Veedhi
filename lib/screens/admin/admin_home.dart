import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:harithaveedhi/login_page.dart';
import 'package:harithaveedhi/screens/admin/admin_feedback_page.dart';
import 'package:harithaveedhi/screens/admin/admin_waste_schedule_page.dart';
import 'package:harithaveedhi/screens/admin/view_assignments_page.dart';
import 'send_notification.dart';
import 'package:harithaveedhi/screens/view_notifications_page.dart';

import 'add_worker.dart';
import 'package:harithaveedhi/worker/add_citizen.dart';
import 'verify_payment.dart';
import 'admin_profile.dart';
import 'citizen_list.dart';
import 'worker_list.dart';
import 'payments.dart';

import 'assign_pickup_page.dart';
import 'search_citizen_house.dart';
import 'add_pickup_day.dart';
import 'manage_days.dart';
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

  @override
  void initState() {
    super.initState();
    loadAdminName();
  }

  Future<void> loadAdminName() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("admins")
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
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Firestore Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: CustomScrollView(
        slivers: [
          // ================= PROFESSIONAL ADMIN BAR =================
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.green[800],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Text(
                "Admin Portal",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green[900]!, Colors.green[700]!],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            actions: [
              _topAction(
                const Icon(Icons.notifications_outlined, color: Colors.white),
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ViewNotificationsPage(
                            userId: "admin", userRole: "admin"))),
              ),
              _topAction(
                const Icon(Icons.logout, color: Colors.white),
                () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ================= ADMIN WELCOME =================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Welcome back,",
                      style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  Text(adminName ?? "Administrator",
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          // ================= CATEGORIZED SECTIONS =================
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSection("Management", [
                  _adminTile("Add Worker", Icons.person_add_outlined,
                      Colors.blue, const AddWorkerPage()),
                  _adminTile("Add Citizen", Icons.person_add_alt_outlined,
                      Colors.green, const AddCitizenPage()),
                  _adminTile("All Citizens", Icons.people_outline,
                      Colors.orange, const ViewAllCitizensPage()),
                  _adminTile("All Workers", Icons.badge_outlined, Colors.purple,
                      const ViewAllWorkersPage()),
                  _adminTile("Profile", Icons.admin_panel_settings_outlined,
                      Colors.teal, AdminProfilePage(adminId: widget.adminId)),
                ]),
                _buildSection("Operations", [
                  _adminTile("Verify Payments", Icons.verified_user_outlined,
                      Colors.green, AdminPaymentVerificationPage()),
                  _adminTile("Assign Pickup", Icons.task_outlined,
                      Colors.indigo, const AssignPickupPage()),
                  _adminTile("View Assignments", Icons.assignment_outlined,
                      Colors.blueGrey, const ViewPickupAssignmentsPage()),
                  _adminTile("Search House", Icons.search_outlined,
                      Colors.amber, const SearchCitizenHousePage()),
                ]),
                _buildSection("Schedules", [
                  _adminTile("Add Day", Icons.calendar_today_outlined,
                      Colors.cyan, const AddPickupDayPage()),
                  _adminTile("Manage Days", Icons.edit_calendar_outlined,
                      Colors.deepOrange, const ManageDaysPage()),
                  _adminTile("Special Waste", Icons.recycling_outlined,
                      Colors.green, const AdminWasteSchedulePage()),
                ]),
                _buildSection("Communication & Logs", [
                  _adminTile(
                      "Send Notification",
                      Icons.send_outlined,
                      Colors.blue,
                      SendNotificationPage(
                          senderId: widget.adminId, senderRole: 'admin')),
                  _adminTile("View Feedbacks", Icons.feedback_outlined,
                      Colors.red, const AdminFeedbackPage()),
                  _adminTile("Payment List", Icons.list_alt_outlined,
                      Colors.black54, const CitizenPaymentListPage()),
                  _adminTile("Settings", Icons.settings_outlined, Colors.grey,
                      AdminSettingsPage(adminId: widget.adminId)),
                ]),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topAction(Widget icon, VoidCallback onTap) {
    return IconButton(onPressed: onTap, icon: icon, splashRadius: 24);
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(title,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                  letterSpacing: 1)),
        ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 2.2,
          children: children,
        ),
      ],
    );
  }

  Widget _adminTile(String title, IconData icon, Color? color, Widget page) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color?.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

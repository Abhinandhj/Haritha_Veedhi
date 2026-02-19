import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProfilePage extends StatefulWidget {
  final String adminId;

  const AdminProfilePage({super.key, required this.adminId});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  final nameController = TextEditingController();
  final wardController = TextEditingController();

  bool editMode = false;
  bool saving = false;

  @override
  void dispose() {
    nameController.dispose();
    wardController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    setState(() => saving = true);

    try {
      await FirebaseFirestore.instance
          .collection("admins")
          .doc(widget.adminId)
          .update({
        "name": nameController.text.trim(),
        "ward_id": wardController.text.trim(),
        "isactive": true, // Always force active on save
      });

      setState(() {
        editMode = false;
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated Successfully")),
      );
    } catch (e) {
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Update failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Profile"),
        actions: [
          IconButton(
            icon: Icon(editMode ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() => editMode = !editMode);
            },
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("admins")
            .doc(widget.adminId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Profile not found"));
          }

          var adminData = snapshot.data!.data() as Map<String, dynamic>;
          if (!editMode) {
            nameController.text = adminData['name'] ?? "";
            wardController.text = adminData['ward_id']?.toString() ?? "";
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.admin_panel_settings,
                            size: 60, color: Colors.green),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        adminData['name'] ?? "Admin",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        "Administrator Role",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      buildField("Display Name", nameController, Icons.person),
                      const SizedBox(height: 16),
                      buildStaticField("Phone Number",
                          adminData['phone'] ?? "N/A", Icons.phone),
                      const SizedBox(height: 16),
                      buildField(
                          "Assigned Ward", wardController, Icons.location_city),
                      const SizedBox(height: 16),
                      // Hardcoded Active status as requested
                      buildStaticField("Status", "Active", Icons.verified_user),
                      const SizedBox(height: 30),

                      if (editMode)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: saving ? null : saveProfile,
                            child: saving
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text("Save Changes",
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildField(
      String label, TextEditingController controller, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.grey[400] : Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: editMode,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.green),
            filled: true,
            fillColor: editMode
                ? (isDark ? Colors.grey[800] : Colors.grey[100])
                : Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: editMode
                  ? const BorderSide(color: Colors.green)
                  : BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget buildStaticField(String label, String value, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.grey[400] : Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.green, size: 20),
              const SizedBox(width: 12),
              Text(value, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}

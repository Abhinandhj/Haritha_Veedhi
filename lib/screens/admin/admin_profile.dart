import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProfilePage extends StatefulWidget {
  final String adminId;

  const AdminProfilePage({super.key, required this.adminId});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  Map<String, dynamic>? adminData;
  bool loading = true;
  bool editMode = false;
  bool saving = false;

  final nameController = TextEditingController();
  final wardController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadAdminProfile();
  }

  Future<void> loadAdminProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("admins")
          .doc(widget.adminId)
          .get();

      if (doc.exists) {
        adminData = doc.data();
        nameController.text = adminData?['name'] ?? "";
        wardController.text = adminData?['ward_id']?.toString() ?? "";
      }

      setState(() => loading = false);
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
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
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (adminData == null) {
      return const Scaffold(
        body: Center(child: Text("No Profile Found")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Admin Profile"),
        backgroundColor: Colors.green,
        actions: [
          if (!editMode)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() => editMode = true);
              },
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 👤 PROFILE ICON
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green,
              child: Icon(Icons.admin_panel_settings,
                  size: 55, color: Colors.white),
            ),

            const SizedBox(height: 20),

            buildField("Name", nameController, editable: editMode),
            buildStaticField("Phone", adminData!['phone'] ?? "Not set"),
            buildField("Ward", wardController, editable: editMode),
            buildStaticField("Status",
                adminData!['isactive'] == true ? "Active" : "Inactive"),
            buildStaticField("Role", adminData!['role'] ?? "admin"),

            const SizedBox(height: 25),

            if (editMode)
              saving
                  ? const CircularProgressIndicator()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: saveProfile,
                          icon: const Icon(Icons.save),
                          label: const Text("Save"),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            setState(() => editMode = false);
                          },
                          child: const Text("Cancel"),
                        )
                      ],
                    )
          ],
        ),
      ),
    );
  }

  // ✏️ Editable field
  Widget buildField(String title, TextEditingController controller,
      {bool editable = false}) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: TextField(
          controller: controller,
          enabled: editable,
          decoration: InputDecoration(
            labelText: title,
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  // 🔒 Static field
  Widget buildStaticField(String title, String value) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text(value, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerProfilePage extends StatefulWidget {
  final String workerId;

  const WorkerProfilePage({
    super.key,
    required this.workerId,
  });

  @override
  State<WorkerProfilePage> createState() => _WorkerProfilePageState();
}

class _WorkerProfilePageState extends State<WorkerProfilePage> {
  final nameController = TextEditingController();
  final wardController = TextEditingController();
  final roleController = TextEditingController();

  bool isEditing = false;
  bool isSaving = false;
  bool isActive = false;

  @override
  void dispose() {
    nameController.dispose();
    wardController.dispose();
    roleController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    setState(() => isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection("workers")
          .doc(widget.workerId)
          .update({
        "name": nameController.text.trim(),
        "ward_id": wardController.text.trim(),
        "role": roleController.text.trim(),
        "isactive": isActive,
      });

      setState(() {
        isEditing = false;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating profile: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Worker Profile"),
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() => isEditing = !isEditing);
            },
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("workers")
            .doc(widget.workerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Worker data not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          if (!isEditing) {
            nameController.text = data["name"] ?? "";
            wardController.text = data["ward_id"] ?? "";
            roleController.text = data["role"] ?? "";
            isActive = data["isactive"] ?? false;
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
                        child:
                            Icon(Icons.person, size: 60, color: Colors.green),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        data["name"] ?? "Worker",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "Collection Agent",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      buildField("Full Name", nameController, Icons.person),
                      const SizedBox(height: 16),
                      buildStaticField(
                          "Email / Phone", data['phone'] ?? "N/A", Icons.phone),
                      const SizedBox(height: 16),
                      buildField(
                          "Assigned Ward", wardController, Icons.location_city),
                      const SizedBox(height: 16),
                      buildField("Job Role", roleController, Icons.badge),
                      const SizedBox(height: 16),
                      const Divider(),
                      SwitchListTile(
                        title: const Text("Working Status"),
                        subtitle:
                            Text(isActive ? "Currently Active" : "On Break"),
                        secondary: Icon(Icons.power_settings_new,
                            color: isActive ? Colors.green : Colors.grey),
                        value: isActive,
                        onChanged: isEditing
                            ? (value) {
                                setState(() {
                                  isActive = value;
                                });
                              }
                            : null,
                      ),
                      const SizedBox(height: 30),
                      if (isEditing)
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
                            onPressed: isSaving ? null : saveProfile,
                            child: isSaving
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text("Update Profile",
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
          enabled: isEditing,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.green),
            filled: true,
            fillColor: isEditing
                ? (isDark ? Colors.grey[800] : Colors.grey[100])
                : Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isEditing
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

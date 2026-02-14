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
  bool isEditing = false;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final wardController = TextEditingController();
  final roleController = TextEditingController();

  bool isActive = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    wardController.dispose();
    roleController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    await FirebaseFirestore.instance
        .collection("workers")
        .doc(widget.workerId)
        .update({
      "name": nameController.text.trim(),
      "phone": phoneController.text.trim(),
      "ward_id": wardController.text.trim(),
      "role": roleController.text.trim(),
      "isactive": isActive,
    });

    setState(() {
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                isEditing = !isEditing;
              });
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
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Worker data not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          nameController.text = data["name"] ?? "";
          phoneController.text = data["phone"] ?? "";
          wardController.text = data["ward_id"] ?? "";
          roleController.text = data["role"] ?? "";
          isActive = data["isactive"] ?? false;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 20),
                _field("Name", nameController),
                const SizedBox(height: 12),
                _field("Phone", phoneController, enabled: false),
                const SizedBox(height: 12),
                _field("Ward ID", wardController),
                const SizedBox(height: 12),
                _field("Role", roleController),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text("Active Status"),
                  value: isActive,
                  onChanged: isEditing
                      ? (value) {
                          setState(() {
                            isActive = value;
                          });
                        }
                      : null,
                ),
                const SizedBox(height: 20),
                if (isEditing)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: saveProfile,
                      child: const Text("Save Profile"),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _field(String label, TextEditingController controller,
      {bool enabled = true}) {
    return TextField(
      controller: controller,
      enabled: isEditing && enabled,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

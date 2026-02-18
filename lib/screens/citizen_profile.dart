import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/theme_manager.dart';

class CitizenProfile extends StatefulWidget {
  final String name, phone, ward, address, houseNumber;

  const CitizenProfile({
    super.key,
    required this.name,
    required this.phone,
    required this.ward,
    required this.address,
    required this.houseNumber,
  });

  @override
  State<CitizenProfile> createState() => _CitizenProfileState();
}

class _CitizenProfileState extends State<CitizenProfile> {
  late TextEditingController nameController;
  late TextEditingController wardController;
  late TextEditingController addressController;
  late TextEditingController houseNumberController;

  bool isEditing = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    wardController = TextEditingController(text: widget.ward);
    addressController = TextEditingController(text: widget.address);
    houseNumberController = TextEditingController(text: widget.houseNumber);
  }

  @override
  void dispose() {
    nameController.dispose();
    wardController.dispose();
    addressController.dispose();
    houseNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile & Settings"),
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
            .collection('citizens')
            .doc(widget.phone)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists && !isEditing) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            nameController.text = data['name'] ?? "";
            wardController.text = data['ward'] ?? "";
            addressController.text = data['address'] ?? "";
            houseNumberController.text = data['houseNumber'] ?? "";
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                        snapshot.hasData
                            ? (snapshot.data!['name'] ?? widget.name)
                            : widget.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.phone,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Personal Information",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                      const SizedBox(height: 16),
                      profileField("Full Name", nameController, Icons.person),
                      const SizedBox(height: 12),
                      profileField(
                          "Ward Number", wardController, Icons.location_city),
                      const SizedBox(height: 12),
                      profileField(
                          "House Number", houseNumberController, Icons.numbers),
                      const SizedBox(height: 12),
                      profileField(
                          "Detailed Address", addressController, Icons.home,
                          maxLines: 2),
                      if (isEditing) ...[
                        const SizedBox(height: 20),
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
                            onPressed: isSaving ? null : _saveProfile,
                            child: isSaving
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text("Update Info",
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                      const SizedBox(height: 30),
                      const Divider(),
                      const SizedBox(height: 10),
                      const Text("App Settings",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: themeManager.themeMode,
                        builder: (context, mode, child) {
                          return SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: mode == ThemeMode.dark,
                            onChanged: (val) => themeManager.toggleTheme(val),
                            title: const Text("Dark Mode"),
                            secondary: const Icon(Icons.dark_mode,
                                color: Colors.green),
                          );
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: true,
                        onChanged: (_) {},
                        title: const Text("Pickup Reminders"),
                        secondary: const Icon(Icons.notifications_active,
                            color: Colors.green),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading:
                            const Icon(Icons.help_outline, color: Colors.green),
                        title: const Text("Help & Support"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {},
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading:
                            const Icon(Icons.info_outline, color: Colors.green),
                        title: const Text("About App"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {},
                      ),
                      const SizedBox(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text("Logout",
                            style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold)),
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(height: 40),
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

  Future<void> _saveProfile() async {
    setState(() => isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('citizens')
          .doc(widget.phone)
          .update({
        'name': nameController.text.trim(),
        'ward': wardController.text.trim(),
        'houseNumber': houseNumberController.text.trim(),
        'address': addressController.text.trim(),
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

  Widget profileField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          enabled: isEditing,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.green, size: 20),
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
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  late TextEditingController phoneController;
  late TextEditingController wardController;
  late TextEditingController addressController;
  late TextEditingController houseNumberController;

  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    phoneController = TextEditingController(text: widget.phone);
    wardController = TextEditingController(text: widget.ward);
    addressController = TextEditingController(text: widget.address);
    houseNumberController = TextEditingController(text: widget.houseNumber);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    wardController.dispose();
    addressController.dispose();
    houseNumberController.dispose();
    super.dispose();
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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            profileField("Name", nameController, Icons.person),
            const SizedBox(height: 16),
            profileField("Phone", phoneController, Icons.phone, enabled: false),
            const SizedBox(height: 16),
            profileField("Ward", wardController, Icons.location_city),
            const SizedBox(height: 16),
            profileField("House Number", houseNumberController, Icons.numbers),
            const SizedBox(height: 16),
            profileField("Address", addressController, Icons.home),
            const SizedBox(height: 20),
            if (isEditing)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('citizens')
                        .doc(phoneController.text) // citizenId
                        .update({
                      'name': nameController.text,
                      'ward': wardController.text,
                      'houseNumber': houseNumberController.text,
                      'address': addressController.text,
                    });

                    setState(() {
                      isEditing = false;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Profile updated successfully")),
                    );
                  },
                  child: const Text("Save Profile"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget profileField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: isEditing && enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        disabledBorder: const OutlineInputBorder(),
      ),
    );
  }
}

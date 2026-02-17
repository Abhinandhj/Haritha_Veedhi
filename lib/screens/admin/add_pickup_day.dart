import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/confirmation_dialog.dart';

class AddPickupDayPage extends StatefulWidget {
  const AddPickupDayPage({super.key});

  @override
  State<AddPickupDayPage> createState() => _AddPickupDayPageState();
}

class _AddPickupDayPageState extends State<AddPickupDayPage> {
  final TextEditingController areaController = TextEditingController();
  final TextEditingController wardController = TextEditingController();
  String selectedDay = "Monday";

  final List<String> days = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  Future<void> saveDay() async {
    if (areaController.text.isEmpty || wardController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    // Confirm Dialog
    bool confirm = await showConfirmationDialog(
      context,
      "Confirm Pickup Day",
      "Are you sure you want to add this pickup day for ${areaController.text}?",
    );

    if (!confirm) return;

    try {
      // Writes to 'pickup_day' collection
      await FirebaseFirestore.instance.collection("pickup_day").add({
        "ward": wardController.text.trim(),
        "area": areaController.text.trim(),
        "day": selectedDay,
        "createdAt": FieldValue.serverTimestamp(),
      });

      areaController.clear();
      wardController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pickup Day Added Successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Pickup Day"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: wardController,
              decoration: const InputDecoration(
                labelText: "Ward Number",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: areaController,
              decoration: const InputDecoration(
                labelText: "Area / Lane Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedDay,
              decoration: const InputDecoration(
                labelText: "Select Day",
                border: OutlineInputBorder(),
              ),
              items: days
                  .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedDay = value!);
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: const Text("Save Pickup Day"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: saveDay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddPickupSchedulePage extends StatefulWidget {
  const AddPickupSchedulePage({super.key});

  @override
  State<AddPickupSchedulePage> createState() => _AddPickupSchedulePageState();
}

class _AddPickupSchedulePageState extends State<AddPickupSchedulePage> {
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

  Future<void> saveSchedule() async {
    if (areaController.text.isEmpty || wardController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection("pickup_schedules").add({
        // 🔥 plural
        "ward": wardController.text.trim(),
        "area": areaController.text.trim(),
        "pickup_day": selectedDay, // 🔥 field changed
        "createdAt": FieldValue.serverTimestamp(),
      });

      areaController.clear();
      wardController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Schedule Added Successfully")),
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
        title: const Text("Manage Pickup Schedule"),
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
                labelText: "Pickup Day",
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
                icon: const Icon(Icons.save),
                label: const Text("Save Schedule"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: saveSchedule,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

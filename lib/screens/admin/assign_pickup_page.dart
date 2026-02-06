import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AssignPickupPage extends StatefulWidget {
  const AssignPickupPage({super.key});

  @override
  State<AssignPickupPage> createState() => _AssignPickupPageState();
}

class _AssignPickupPageState extends State<AssignPickupPage> {
  String? selectedWorkerId;
  String? selectedWorkerName;
  String selectedDay = "Monday";

  final TextEditingController areaController = TextEditingController();
  final TextEditingController wardController = TextEditingController();

  final List<String> days = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  Future<void> assignPickup() async {
    if (selectedWorkerId == null ||
        areaController.text.isEmpty ||
        wardController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("pickup_assignments").add({
      "workerId": selectedWorkerId,
      "workerName": selectedWorkerName,
      "area": areaController.text.trim(),
      "ward": wardController.text.trim(),
      "day": selectedDay,
      "createdAt": Timestamp.now(),
    });

    areaController.clear();
    wardController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pickup Assigned Successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text("Assign Pickup Schedule"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔽 Worker Dropdown
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection("workers").snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: "Select Worker",
                    border: OutlineInputBorder(),
                  ),
                  items: snapshot.data!.docs.map((doc) {
                    return DropdownMenuItem<String>(
                      value: doc.id,
                      child: Text(doc['name']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    final workerDoc = snapshot.data!.docs
                        .firstWhere((doc) => doc.id == value);

                    setState(() {
                      selectedWorkerId = value;
                      selectedWorkerName = workerDoc['name'];
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 14),

            // 📍 Area
            TextField(
              controller: areaController,
              decoration: const InputDecoration(
                labelText: "Area Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 14),

            // 🏘️ Ward
            TextField(
              controller: wardController,
              decoration: const InputDecoration(
                labelText: "Ward Number",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 14),

            // 📅 Day Dropdown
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

            // ✅ Assign Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.assignment_turned_in),
                label: const Text("Assign Pickup"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: assignPickup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminWasteSchedulePage extends StatefulWidget {
  const AdminWasteSchedulePage({super.key});

  @override
  State<AdminWasteSchedulePage> createState() => _AdminWasteSchedulePageState();
}

class _AdminWasteSchedulePageState extends State<AdminWasteSchedulePage> {
  List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  // 🔥 Edit popup
  void editWaste(String monthName, int monthIndex) {
    showDialog(
      context: context,
      builder: (_) => StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("special_waste_schedule")
              .doc(monthIndex.toString())
              .snapshots(),
          builder: (context, snapshot) {
            Map<String, dynamic> data = {};
            if (snapshot.hasData && snapshot.data!.exists) {
              data = snapshot.data!.data() as Map<String, dynamic>;
            }

            TextEditingController wasteController =
                TextEditingController(text: data['waste'] ?? "");
            TextEditingController typeController =
                TextEditingController(text: data['wasteType'] ?? "");
            TextEditingController scheduleController =
                TextEditingController(text: data['schedule'] ?? "");

            return AlertDialog(
              title: Text("Edit $monthName Waste"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: wasteController,
                      decoration:
                          const InputDecoration(labelText: "Waste Description"),
                    ),
                    TextField(
                      controller: typeController,
                      decoration:
                          const InputDecoration(labelText: "Type of Waste"),
                    ),
                    TextField(
                      controller: scheduleController,
                      decoration: const InputDecoration(
                          labelText: "Collection Schedule"),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel")),
                ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection("special_waste_schedule")
                        .doc(monthIndex.toString())
                        .set({
                      "waste": wasteController.text.trim(),
                      "wasteType": typeController.text.trim(),
                      "schedule": scheduleController.text.trim(),
                      "timestamp": FieldValue.serverTimestamp()
                    }, SetOptions(merge: true));

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Updated Successfully")),
                    );
                  },
                  child: const Text("Update"),
                )
              ],
            );
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly Special Waste"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("special_waste_schedule")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: months.length,
            itemBuilder: (context, index) {
              String month = months[index];
              String monthId = (index + 1).toString(); // 1-indexed

              // find document for this month
              var doc = docs.where((d) => d.id == monthId).toList();

              String waste = "Not set";
              String type = "";
              if (doc.isNotEmpty) {
                waste = doc.first['waste'] ?? "Not set";
                type = doc.first['wasteType'] ?? "";
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.recycling, color: Colors.green),
                  title: Text(month,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle:
                      Text(type.isNotEmpty ? "$type: $waste" : "Waste: $waste"),
                  trailing: const Icon(Icons.edit, color: Colors.grey),
                  onTap: () => editWaste(month, index + 1),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

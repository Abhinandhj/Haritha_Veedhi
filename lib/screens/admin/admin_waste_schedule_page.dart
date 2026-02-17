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

  /// 🔥 EDIT POPUP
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
              TextEditingController(text: data["waste"] ?? "");

          return AlertDialog(
            title: Text("Edit $monthName Waste"),
            content: TextField(
              controller: wasteController,
              decoration: const InputDecoration(
                labelText: "Enter waste for this month",
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel")),

              /// 🔥 UPDATE WITH CONFIRM POPUP
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  bool? confirm = await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Confirm Update"),
                      content: const Text("Update this month's waste?"),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Cancel")),
                        ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text("Yes Update"))
                      ],
                    ),
                  );

                  if (confirm != true) return;

                  await FirebaseFirestore.instance
                      .collection("special_waste_schedule")
                      .doc(monthIndex.toString())
                      .set({
                    "waste": wasteController.text.trim(),
                    "timestamp": FieldValue.serverTimestamp(),
                  }, SetOptions(merge: true));

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("$monthName updated successfully")),
                  );
                },
                child: const Text("Update"),
              )
            ],
          );
        },
      ),
    );
  }

  /// 🔥 MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly Special Waste"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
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
              String docId = (index + 1).toString();

              var filtered = docs.where((d) => d.id == docId).toList();

              String waste = "Not set";

              if (filtered.isNotEmpty) {
                var d = filtered.first.data() as Map<String, dynamic>;
                waste = d["waste"] ?? "Not set";
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.recycling, color: Colors.green),
                  title: Text(month,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Waste: $waste"),
                  trailing: const Icon(Icons.edit),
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

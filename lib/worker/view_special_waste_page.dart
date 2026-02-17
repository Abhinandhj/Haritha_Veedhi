import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewSpecialWastePage extends StatelessWidget {
  const ViewSpecialWastePage({super.key});

  final List<String> months = const [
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

  @override
  Widget build(BuildContext context) {
    int currentMonthIndex = DateTime.now().month; // 1-indexed

    return Scaffold(
      appBar: AppBar(
        title: const Text("Annual Special Waste Schedule"),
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
              String monthName = months[index];
              String monthId = (index + 1).toString();
              bool isCurrentMonth = (index + 1) == currentMonthIndex;

              // find document for this month
              var doc = docs.where((d) => d.id == monthId).toList();

              String waste = "Not set";
              String type = "";
              String schedule = "";
              if (doc.isNotEmpty) {
                waste = doc.first['waste'] ?? "Not set";
                type = doc.first['wasteType'] ?? "Special";
                schedule = doc.first['schedule'] ?? "";
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: isCurrentMonth
                      ? const BorderSide(color: Colors.green, width: 2)
                      : BorderSide.none,
                ),
                elevation: isCurrentMonth ? 5 : 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        isCurrentMonth ? Colors.green : Colors.green.shade100,
                    child: Icon(
                      Icons.recycling,
                      color: isCurrentMonth ? Colors.white : Colors.green,
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(monthName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isCurrentMonth ? Colors.green : Colors.black,
                          )),
                      if (isCurrentMonth)
                        Container(
                          margin: const EdgeInsets.only(left: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text("CURRENT",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (type.isNotEmpty)
                        Text(type,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.green)),
                      Text(waste),
                      if (schedule.isNotEmpty)
                        Text("📅 $schedule",
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                                fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

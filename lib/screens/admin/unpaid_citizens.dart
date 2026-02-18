import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UnpaidCitizensPage extends StatefulWidget {
  const UnpaidCitizensPage({super.key});

  @override
  State<UnpaidCitizensPage> createState() => _UnpaidCitizensPageState();
}

class _UnpaidCitizensPageState extends State<UnpaidCitizensPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  Future<void> sendReminder(String phone) async {
    await FirebaseFirestore.instance.collection("admin_notifications").add({
      "title": "Payment Reminder",
      "message": "Citizen $phone has not completed payment.",
      "read": false,
      "time": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Unpaid Citizens"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by phone or house number",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("citizens")
                  .where("paymentDone", isEqualTo: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text("All citizens have paid ✅"));
                }

                // Apply local filtering
                final filteredDocs = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? "").toString().toLowerCase();
                  final phone = (data['phone'] ?? "").toString().toLowerCase();
                  final house =
                      (data['houseNumber'] ?? "").toString().toLowerCase();

                  return name.contains(_searchQuery) ||
                      phone.contains(_searchQuery) ||
                      house.contains(_searchQuery);
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(
                      child: Text("No matching unpaid citizens found"));
                }

                return ListView.builder(
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final data =
                        filteredDocs[index].data() as Map<String, dynamic>;
                    final phone = data['phone'] ?? "No Phone";
                    final house = data['houseNumber'] ?? "N/A";

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.warning, color: Colors.red),
                        title: Text(data['name'] ?? "No Name"),
                        subtitle: Text("Phone: $phone\nHouse No: $house"),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.send, color: Colors.blue),
                          onPressed: () async {
                            await sendReminder(phone);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("✅ Reminder sent to admin"),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

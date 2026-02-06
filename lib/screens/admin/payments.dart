import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class CitizenPaymentListPage extends StatefulWidget {
  const CitizenPaymentListPage({super.key});

  @override
  State<CitizenPaymentListPage> createState() =>
      _CitizenPaymentListPageState();
}

class _CitizenPaymentListPageState extends State<CitizenPaymentListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String searchPhone = "";
  String selectedMonth = "All";

  final List<String> months = [
    "All",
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
    "December",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Payments")),
      body: Column(
        children: [
          // ✅ SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "Search by phone number",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchPhone = value.trim();
                });
              },
            ),
          ),

          // ✅ MONTH FILTER DROPDOWN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButtonFormField<String>(
              value: selectedMonth,
              decoration: const InputDecoration(
                labelText: "Filter by Month",
                border: OutlineInputBorder(),
              ),
              items: months
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(m),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedMonth = value!;
                });
              },
            ),
          ),

          const SizedBox(height: 8),

          // ✅ PAYMENT LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("payments")
                  .snapshots(), // ✅ REALTIME
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text("No payments recorded"));
                }

                final allDocs = snapshot.data!.docs;

                // ✅ APPLY SEARCH + MONTH FILTER
                final filteredDocs = allDocs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final citizen =
                      data['phone'] ?? data['citizenId'] ?? "";

                  final rawDate =
                      data['date'] ?? data['payment_date'];
                  DateTime? time = rawDate != null
                      ? (rawDate as Timestamp).toDate()
                      : null;

                  final monthName = time != null
                      ? DateFormat('MMMM').format(time)
                      : "";

                  final matchesPhone = citizen
                      .toString()
                      .contains(searchPhone);

                  final matchesMonth = selectedMonth == "All"
                      ? true
                      : monthName == selectedMonth;

                  return matchesPhone && matchesMonth;
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(
                      child: Text("No matching records"));
                }

                return Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      final data = filteredDocs[index].data()
                          as Map<String, dynamic>;

                      final rawDate =
                          data['date'] ?? data['payment_date'];
                      final time = rawDate != null
                          ? (rawDate as Timestamp).toDate()
                          : null;

                      final amount = data['amount'];
                      final citizen = data['phone'] ??
                          data['citizenId'] ??
                          "Unknown";

                      final method = data['method'] ??
                          data['mode_of_payment'] ??
                          "N/A";

                      final status =
                          data['status'] ?? "Pending";

                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: const Icon(Icons.payment,
                              color: Colors.green),
                          title: Text("₹$amount"),
                          subtitle: Text(
                            "Citizen: $citizen\n"
                            "Method: $method\n"
                            "Status: $status\n"
                            "Date: ${time != null ? DateFormat('dd MMM yyyy').format(time) : 'N/A'}",
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

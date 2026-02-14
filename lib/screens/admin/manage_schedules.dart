import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageSchedulesPage extends StatefulWidget {
  const ManageSchedulesPage({super.key});

  @override
  State<ManageSchedulesPage> createState() => _ManageSchedulesPageState();
}

class _ManageSchedulesPageState extends State<ManageSchedulesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Schedules"),
        backgroundColor: Colors.green,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Pickup Days"),
            Tab(text: "Worker Assignments"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList("pickup_schedules"), // 🔥 plural changed
          _buildList("pickup_assignments"),
        ],
      ),
    );
  }

  Widget _buildList(String collectionName) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(collectionName)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text("No records found"));
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final id = docs[index].id;

            final ward = data['ward'] ?? '?';
            final area = data['area'] ?? '?';

            // Discriminate based on collection to show relevant info
            String title = "Ward: $ward, Area: $area";
            String subtitle = "";

            if (collectionName == "pickup_schedules") {
              // 🔥 plural
              subtitle =
                  "Day: ${data['pickup_day'] ?? 'N/A'}"; // 🔥 field changed
            } else {
              subtitle = "Worker: ${data['workerName'] ?? 'Unknown'}";
            }

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                title: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(subtitle),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteDoc(collectionName, id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteDoc(String collection, String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Record?"),
        content: const Text("This cannot be undone."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm) {
      await FirebaseFirestore.instance
          .collection(collection)
          .doc(docId)
          .delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Deleted successfully")));
      }
    }
  }
}

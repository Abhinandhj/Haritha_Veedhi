import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CitizenSendNotificationPage extends StatefulWidget {
  final String citizenId; // citizen phone or UID

  const CitizenSendNotificationPage({super.key, required this.citizenId});

  @override
  _CitizenSendNotificationPageState createState() =>
      _CitizenSendNotificationPageState();
}

class _CitizenSendNotificationPageState
    extends State<CitizenSendNotificationPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  String? selectedWorkerId;
  bool loading = true;

  List<Map<String, dynamic>> workers = [];

  @override
  void initState() {
    super.initState();
    loadWorkers();
  }

  // ---------------------------------------------------
  // ✅ Load all workers from Firestore
  // ---------------------------------------------------
  Future<void> loadWorkers() async {
    try {
      final QuerySnapshot snap =
          await FirebaseFirestore.instance.collection("workers").get();

      workers = snap.docs
          .map((d) => {
                "id": d.id,
                "name": d["name"] ?? "Unknown Worker",
              })
          .toList();

      setState(() => loading = false);
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading workers: $e")),
      );
    }
  }

  // ---------------------------------------------------
  // ✅ Send Notification to worker OR all workers
  // ---------------------------------------------------
  Future<void> sendNotification() async {
    if (titleController.text.trim().isEmpty ||
        messageController.text.trim().isEmpty ||
        selectedWorkerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final String target =
        selectedWorkerId == "ALL" ? "all_workers" : "worker_$selectedWorkerId";

    try {
      await FirebaseFirestore.instance.collection("notifications").add({
        "title": titleController.text.trim(),
        "message": messageController.text.trim(),
        "sender": "citizen_${widget.citizenId}",
        "target": target,
        "timestamp": Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Notification Sent")),
      );

      titleController.clear();
      messageController.clear();
      selectedWorkerId = null;
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error sending: $e")),
      );
    }
  }

  // ---------------------------------------------------
  // UI
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Send Notification to Worker"),
        backgroundColor: Colors.green,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // ------------------------------------
                    // TITLE INPUT
                    // ------------------------------------
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: "Title",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ------------------------------------
                    // MESSAGE INPUT
                    // ------------------------------------
                    TextField(
                      controller: messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Message",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ------------------------------------
                    // WORKER DROPDOWN
                    // ------------------------------------
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Select Worker",
                        border: OutlineInputBorder(),
                      ),
                      value: selectedWorkerId,
                      items: [
                        const DropdownMenuItem(
                          value: "ALL",
                          child: Text("Send to ALL Workers"),
                        ),
                        ...workers.map(
                          (worker) => DropdownMenuItem(
                            value: worker["id"],
                            child: Text(worker["name"]),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() => selectedWorkerId = val);
                      },
                    ),
                    const SizedBox(height: 20),

                    // ------------------------------------
                    // SEND BUTTON
                    // ------------------------------------
                    ElevatedButton(
                      onPressed: sendNotification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text(
                        "Send Notification",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

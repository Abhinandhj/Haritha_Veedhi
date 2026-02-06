import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotifyWorkerFromCitizen extends StatefulWidget {
  final String citizenId;

  const NotifyWorkerFromCitizen({super.key, required this.citizenId});

  @override
  State<NotifyWorkerFromCitizen> createState() =>
      _NotifyWorkerFromCitizenState();
}

class _NotifyWorkerFromCitizenState extends State<NotifyWorkerFromCitizen> {
  final TextEditingController workerIdController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController msgController = TextEditingController();

  Future<void> sendNotification() async {
    if (workerIdController.text.isEmpty ||
        titleController.text.isEmpty ||
        msgController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("All fields required")));
      return;
    }

    await FirebaseFirestore.instance.collection('notifications').add({
      'sender': widget.citizenId,
      'target': workerIdController.text.trim(),
      'title': titleController.text.trim(),
      'message': msgController.text.trim(),
      'timestamp': Timestamp.now(),
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Sent to worker")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Send to Worker"), backgroundColor: Colors.green),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: workerIdController,
              decoration: const InputDecoration(
                  labelText: "Worker Phone / ID", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                  labelText: "Title", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: msgController,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: "Message", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendNotification,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Send"),
            )
          ],
        ),
      ),
    );
  }
}

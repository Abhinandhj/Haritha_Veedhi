import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotifyAdminFromCitizen extends StatefulWidget {
  final String citizenId;

  const NotifyAdminFromCitizen({super.key, required this.citizenId});

  @override
  State<NotifyAdminFromCitizen> createState() => _NotifyAdminFromCitizenState();
}

class _NotifyAdminFromCitizenState extends State<NotifyAdminFromCitizen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController msgController = TextEditingController();

  Future<void> sendNotification() async {
    if (titleController.text.isEmpty || msgController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("All fields required")));
      return;
    }

    await FirebaseFirestore.instance.collection('notifications').add({
      'senderId': widget.citizenId,
      'senderRole': 'citizen',
      'targetId': 'admin',
      'targetRole': 'admin',
      'title': titleController.text.trim(),
      'message': msgController.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Sent to admin")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Send to Admin"), backgroundColor: Colors.green),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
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

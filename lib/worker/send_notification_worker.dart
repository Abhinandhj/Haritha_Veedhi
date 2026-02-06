import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerSendNotificationPage extends StatefulWidget {
  final String workerId;

  const WorkerSendNotificationPage({super.key, required this.workerId});

  @override
  State<WorkerSendNotificationPage> createState() =>
      _WorkerSendNotificationPageState();
}

class _WorkerSendNotificationPageState
    extends State<WorkerSendNotificationPage> {
  final TextEditingController receiverIdController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  bool isSending = false;

  Future<void> sendNotification() async {
    if (receiverIdController.text.isEmpty ||
        titleController.text.isEmpty ||
        messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    setState(() => isSending = true);

    try {
      await FirebaseFirestore.instance.collection('notification').add({
        'senderId': widget.workerId,
        'senderRole': 'worker',
        'receiverId': receiverIdController.text.trim(),
        'title': titleController.text.trim(),
        'message': messageController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Notification sent successfully")),
      );

      receiverIdController.clear();
      titleController.clear();
      messageController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Worker Send Notification"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: receiverIdController,
              decoration: const InputDecoration(
                labelText: "Receiver ID (Citizen/Admin)",
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(labelText: "Message"),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isSending ? null : sendNotification,
              child: isSending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Send Notification"),
            ),
          ],
        ),
      ),
    );
  }
}

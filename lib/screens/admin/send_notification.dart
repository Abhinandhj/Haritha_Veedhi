import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SendNotificationPage extends StatefulWidget {
  final String senderId;
  final String senderRole;

  const SendNotificationPage({
    super.key,
    required this.senderId,
    required this.senderRole,
  });

  @override
  State<SendNotificationPage> createState() => _SendNotificationPageState();
}

class _SendNotificationPageState extends State<SendNotificationPage> {
  final TextEditingController receiverIdController = TextEditingController();
  final TextEditingController receiverRoleController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  Future<void> sendNotification() async {
    if (receiverIdController.text.isEmpty ||
        receiverRoleController.text.isEmpty ||
        titleController.text.isEmpty ||
        messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('notification').add({
      'senderId': widget.senderId,
      'senderRole': widget.senderRole,
      'receiverId': receiverIdController.text.trim(),
      'receiverRole': receiverRoleController.text.trim(),
      'title': titleController.text.trim(),
      'message': messageController.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Notification sent")),
    );

    receiverIdController.clear();
    receiverRoleController.clear();
    titleController.clear();
    messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Send Notification"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: receiverIdController,
              decoration: const InputDecoration(labelText: "Receiver ID"),
            ),
            TextField(
              controller: receiverRoleController,
              decoration: const InputDecoration(labelText: "Receiver Role"),
            ),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(labelText: "Message"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendNotification,
              child: const Text("Send"),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:harithaveedhi/notification_service.dart';

class CitizenSendNotification extends StatefulWidget {
  final String citizenId;

  const CitizenSendNotification({super.key, required this.citizenId});

  @override
  State<CitizenSendNotification> createState() =>
      _CitizenSendNotificationState();
}

class _CitizenSendNotificationState extends State<CitizenSendNotification> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  String selectedTarget = 'admin'; // admin or worker

  Future<void> send() async {
    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields required")),
      );
      return;
    }

    if (selectedTarget == 'admin') {
      // Citizen → Admin
      await NotificationService.sendNotification(
        senderId: widget.citizenId,
        senderRole: 'citizen',
        targetId: 'admin',
        targetRole: 'admin',
        title: titleController.text.trim(),
        message: messageController.text.trim(),
      );
    } else {
      // Citizen → All Workers
      await NotificationService.sendNotification(
        senderId: widget.citizenId,
        senderRole: 'citizen',
        targetId: 'all',
        targetRole: 'worker',
        title: titleController.text.trim(),
        message: messageController.text.trim(),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Notification sent")),
    );

    Navigator.pop(context);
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
            DropdownButtonFormField<String>(
              value: selectedTarget,
              items: const [
                DropdownMenuItem(
                  value: 'admin',
                  child: Text("Send to Admin"),
                ),
                DropdownMenuItem(
                  value: 'worker',
                  child: Text("Send to All Workers"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedTarget = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Send To",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Message",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: send,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Send"),
            ),
          ],
        ),
      ),
    );
  }
}

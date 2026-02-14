import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SendNotificationPage extends StatefulWidget {
  final String senderId;
  final String senderRole;
  final String? houseNo; // citizen house number if logged in

  const SendNotificationPage({
    super.key,
    required this.senderId,
    required this.senderRole,
    this.houseNo,
  });

  @override
  State<SendNotificationPage> createState() => _SendNotificationPageState();
}

class _SendNotificationPageState extends State<SendNotificationPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  final TextEditingController houseController = TextEditingController();

  String sendType = "citizen";
  String? selectedWorkerId;
  String? selectedWorkerName;

  Future<void> sendNotification() async {
    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter title & message")),
      );
      return;
    }

    String receiverId = "";
    String receiverRole = "";

    // 🔵 SEND TO CITIZEN (HOUSE NUMBER)
    if (sendType == "citizen") {
      if (houseController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter house number")),
        );
        return;
      }
      receiverId = houseController.text.trim();
      receiverRole = "citizen";
    }

    // 🔵 SEND TO ADMIN DIRECT
    if (sendType == "admin") {
      receiverId = "admin";
      receiverRole = "admin";
    }

    // 🔵 SEND TO WORKER DROPDOWN
    if (sendType == "worker") {
      if (selectedWorkerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Select worker")),
        );
        return;
      }
      receiverId = selectedWorkerId!;
      receiverRole = "worker";
    }

    await FirebaseFirestore.instance.collection('notification').add({
      'senderId': widget.senderId,
      'senderRole': widget.senderRole,
      'receiverId': receiverId,
      'receiverRole': receiverRole,
      'title': titleController.text.trim(),
      'message': messageController.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Notification Sent")),
    );

    titleController.clear();
    messageController.clear();
    houseController.clear();
    setState(() {
      selectedWorkerId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Send Notification"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔴 SELECT SEND TYPE
            DropdownButtonFormField(
              value: sendType,
              items: const [
                DropdownMenuItem(
                    value: "citizen", child: Text("Send to Citizen")),
                DropdownMenuItem(
                    value: "worker", child: Text("Send to Worker")),
                DropdownMenuItem(value: "admin", child: Text("Send to Admin")),
              ],
              onChanged: (v) {
                setState(() {
                  sendType = v!;
                });
              },
              decoration: const InputDecoration(labelText: "Send To"),
            ),

            const SizedBox(height: 15),

            /// 🏠 HOUSE NUMBER FIELD
            if (sendType == "citizen")
              TextField(
                controller: houseController,
                decoration:
                    const InputDecoration(labelText: "Enter House Number"),
              ),

            /// 👷 WORKER DROPDOWN
            if (sendType == "worker")
              StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('workers')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  var workers = snapshot.data!.docs;

                  return DropdownButtonFormField<String>(
                    value: selectedWorkerId,
                    hint: const Text("Select Worker"),
                    items: workers.map((w) {
                      return DropdownMenuItem(
                        value: w.id,
                        child: Text(w['name'] ?? 'No Name'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedWorkerId = val;
                      });
                    },
                  );
                },
              ),

            const SizedBox(height: 15),

            /// TITLE
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            const SizedBox(height: 10),

            /// MESSAGE
            TextField(
              controller: messageController,
              decoration: const InputDecoration(labelText: "Message"),
              maxLines: 3,
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: sendNotification,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Send"),
            ),
          ],
        ),
      ),
    );
  }
}

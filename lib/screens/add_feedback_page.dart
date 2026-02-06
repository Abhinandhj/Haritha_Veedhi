import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddFeedbackPage extends StatefulWidget {
  final String citizenId;
  final String citizenName;
  final String ward;

  const AddFeedbackPage({
    super.key,
    required this.citizenId,
    required this.citizenName,
    required this.ward,
  });

  @override
  State<AddFeedbackPage> createState() => _AddFeedbackPageState();
}

class _AddFeedbackPageState extends State<AddFeedbackPage> {
  String type = 'Complaint';
  final TextEditingController messageCtrl = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    if (messageCtrl.text.trim().isEmpty) return;

    setState(() => loading = true);

    await FirebaseFirestore.instance.collection('feedback_reports').add({
      'citizenId': widget.citizenId,
      'citizenName': widget.citizenName,
      'ward': widget.ward,
      'type': type,
      'message': messageCtrl.text.trim(),
      'status': 'Submitted',
      'adminReply': '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() => loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Submitted successfully")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Feedback / Report")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField(
              value: type,
              items: const [
                DropdownMenuItem(value: 'Complaint', child: Text("Complaint")),
                DropdownMenuItem(value: 'Feedback', child: Text("Feedback")),
              ],
              onChanged: (v) => setState(() => type = v!),
              decoration: const InputDecoration(labelText: "Type"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: messageCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Your message",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: loading ? null : submit,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Submit"),
            )
          ],
        ),
      ),
    );
  }
}

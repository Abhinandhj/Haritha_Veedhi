import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/confirmation_dialog.dart';

class AddWorkerPage extends StatefulWidget {
  const AddWorkerPage({super.key});
  @override
  State<AddWorkerPage> createState() => _AddWorkerPageState();
}

class _AddWorkerPageState extends State<AddWorkerPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final ward = TextEditingController();

  Future<void> addWorker() async {
    final p = phone.text.trim();

    // Confirm Dialog
    bool confirm = await showConfirmationDialog(
      context,
      "Add Worker",
      "Are you sure you want to add ${name.text} as a worker?",
    );

    if (!confirm) return;

    await FirebaseFirestore.instance.collection("workers").doc(p).set({
      "name": name.text.trim(),
      "phone": "+91$p",
      "ward_id": ward.text.trim(),
      "role": "worker",
      "isactive": true,
      "admin_id": "10",
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Worker Added")),
    );

    name.clear();
    phone.clear();
    ward.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Add Worker"), backgroundColor: Colors.green),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Worker Name")),
            TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: "Phone")),
            TextField(
                controller: ward,
                decoration: const InputDecoration(labelText: "Ward")),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: addWorker, child: const Text("Add Worker")),
          ],
        ),
      ),
    );
  }
}

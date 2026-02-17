import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/confirmation_dialog.dart';

class AddCitizenPage extends StatefulWidget {
  const AddCitizenPage({super.key});

  @override
  State<AddCitizenPage> createState() => _AddCitizenPageState();
}

class _AddCitizenPageState extends State<AddCitizenPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final ward = TextEditingController();
  final area = TextEditingController();
  final houseNumber = TextEditingController();

  void addCitizen() async {
    // Confirm Dialog
    bool confirm = await showConfirmationDialog(
      context,
      "Add Citizen",
      "Are you sure you want to add ${name.text} as a citizen?",
    );

    if (!confirm) return;
    await FirebaseFirestore.instance.collection("citizens").add({
      "name": name.text.trim(),
      "phone": phone.text.trim(),
      "ward": ward.text.trim(),
      "area": area.text.trim(),
      "houseNumber": houseNumber.text.trim(),
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Citizen Added")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Citizen")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: "Phone")),
            TextField(
                controller: ward,
                decoration: const InputDecoration(labelText: "Ward")),
            TextField(
                controller: area,
                decoration:
                    const InputDecoration(labelText: "Area / Lane Name")),
            TextField(
                controller: houseNumber,
                decoration: const InputDecoration(labelText: "House Number")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: addCitizen, child: const Text("Save"))
          ],
        ),
      ),
    );
  }
}

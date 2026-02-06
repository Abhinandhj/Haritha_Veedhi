import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddCitizenPage extends StatefulWidget {
  const AddCitizenPage({super.key});

  @override
  State<AddCitizenPage> createState() => _AddCitizenPageState();
}

class _AddCitizenPageState extends State<AddCitizenPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final ward = TextEditingController();

  void addCitizen() async {
    await FirebaseFirestore.instance.collection("citizens").add({
      "name": name.text,
      "phone": phone.text,
      "ward": ward.text,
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
            const SizedBox(height: 20),
            ElevatedButton(onPressed: addCitizen, child: const Text("Save"))
          ],
        ),
      ),
    );
  }
}

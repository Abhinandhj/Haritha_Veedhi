import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Settings"), backgroundColor: Colors.green),
      body: ListView(
        children: [
          SwitchListTile(
            value: true,
            onChanged: (_) {},
            title: const Text("Auto Pickup Reminder"),
          ),
          ListTile(
            title: const Text("Change Language"),
            trailing: const Icon(Icons.arrow_forward_ios),
          ),
          ListTile(
            title: const Text("Logout"),
            trailing: const Icon(Icons.logout),
          ),
        ],
      ),
    );
  }
}

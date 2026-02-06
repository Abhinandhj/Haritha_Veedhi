import 'package:flutter/material.dart';

class WorkerDashboard extends StatelessWidget {
  final Map<String, String> user;
  final VoidCallback onLogout;

  const WorkerDashboard({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Worker Dashboard"),
        actions: [
          IconButton(onPressed: onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: const Center(child: Text("Welcome Worker")),
    );
  }
}

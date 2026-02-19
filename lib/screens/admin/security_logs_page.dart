import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SecurityLogsPage extends StatelessWidget {
  const SecurityLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> logs = [
      {
        "action": "Admin Login",
        "time": DateTime.now().subtract(const Duration(minutes: 5)),
        "status": "Success"
      },
      {
        "action": "System Update",
        "time": DateTime.now().subtract(const Duration(hours: 1)),
        "status": "Completed"
      },
      {
        "action": "Worker Added",
        "time": DateTime.now().subtract(const Duration(hours: 3)),
        "status": "Success"
      },
      {
        "action": "Password Reset",
        "time": DateTime.now().subtract(const Duration(days: 1)),
        "status": "Success"
      },
      {
        "action": "Database Backup",
        "time": DateTime.now().subtract(const Duration(days: 2)),
        "status": "Verified"
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Security Logs"),
      ),
      body: ListView.separated(
        itemCount: logs.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final log = logs[index];
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.history, color: Colors.white, size: 20),
            ),
            title: Text(log['action'],
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle:
                Text(DateFormat('dd MMM yyyy, hh:mm a').format(log['time'])),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                log['status'],
                style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}

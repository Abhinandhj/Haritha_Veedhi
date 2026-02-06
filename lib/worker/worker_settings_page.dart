import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class WorkerSettingsPage extends StatelessWidget {
  const WorkerSettingsPage({super.key});

  void _openLocationSettings(BuildContext context) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Reset Location Permission"),
        content: const Text(
          "To reset location access, please disable the permission in system settings and return to the app.\n\n"
          "This is required for live collection tracking.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Colors.green),
                title: const Text("Reset Location Permission"),
                subtitle: const Text(
                  "Required for live tracking during waste collection",
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _openLocationSettings(context),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const ListTile(
                leading: Icon(Icons.info_outline, color: Colors.green),
                title: Text("Why location is needed"),
                subtitle: Text(
                  "Your location is shared only during active collection "
                  "to help citizens track waste pickup in real time.",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

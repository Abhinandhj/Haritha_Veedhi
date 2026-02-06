import 'package:flutter/material.dart';

class RoleSelection extends StatelessWidget {
  final Function(String) onSelectRole;

  const RoleSelection({super.key, required this.onSelectRole});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Select Your Role",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 40),

            _roleButton(context, "Admin", Icons.admin_panel_settings, "admin"),
            SizedBox(height: 20),

            _roleButton(context, "Worker", Icons.engineering, "worker"),
            SizedBox(height: 20),

            _roleButton(context, "Citizen", Icons.person, "citizen"),
          ],
        ),
      ),
    );
  }

  Widget _roleButton(
    BuildContext context,
    String text,
    IconData icon,
    String role,
  ) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, 55),
        backgroundColor: Colors.green.shade700,
      ),
      onPressed: () => onSelectRole(role),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white),
          SizedBox(width: 10),
          Text(text, style: TextStyle(fontSize: 20, color: Colors.white)),
        ],
      ),
    );
  }
}

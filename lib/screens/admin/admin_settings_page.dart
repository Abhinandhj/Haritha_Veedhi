import 'package:flutter/material.dart';
import '../../utils/theme_manager.dart';
import 'send_notification.dart';
import 'security_logs_page.dart';

class AdminSettingsPage extends StatelessWidget {
  final String adminId;

  const AdminSettingsPage({super.key, required this.adminId});

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("System Help"),
        content: const Text(
          "For technical support or feature requests, please contact the development team at support@harithaveedhi.org.\n\n"
          "Version: 1.0.0 (Admin Edition)",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Terms of Service"),
        content: const SingleChildScrollView(
          child: Text(
            "1. You agree to use the Haritha Veedhi portal responsibly.\n\n"
            "2. Data privacy and citizen confidentiality are mandatory.\n\n"
            "3. Any misuse of administrative clearance will result in access revocation.\n\n"
            "4. Operational data must be stored and verified accurately.",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Settings"),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "System Appearance",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeManager.themeMode,
            builder: (context, mode, child) {
              return SwitchListTile(
                value: mode == ThemeMode.dark,
                onChanged: (val) {
                  themeManager.toggleTheme(val);
                },
                title: const Text("Dark mode"),
                secondary: const Icon(Icons.dark_mode, color: Colors.green),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Administrative Settings",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
          ListTile(
            leading:
                const Icon(Icons.notifications_active, color: Colors.green),
            title: const Text("Broadcast Notifications"),
            subtitle: const Text("Configure global alert settings"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SendNotificationPage(
                    senderId: adminId,
                    senderRole: "admin",
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.security, color: Colors.green),
            title: const Text("Security Logs"),
            subtitle: const Text("View system access history"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SecurityLogsPage()),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Support",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.contact_support, color: Colors.green),
            title: const Text("System Help"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showHelpDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.description, color: Colors.green),
            title: const Text("Terms of Service"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showTermsDialog(context),
          ),
        ],
      ),
    );
  }
}

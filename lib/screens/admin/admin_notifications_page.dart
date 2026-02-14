// admin_notifications_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminNotificationsPage extends StatefulWidget {
  const AdminNotificationsPage({super.key});

  @override
  State<AdminNotificationsPage> createState() => _AdminNotificationsPageState();
}

class _AdminNotificationsPageState extends State<AdminNotificationsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _targetIdController = TextEditingController();

  bool _isSending = false;

  /// Options for where the admin wants to send the notification.
  /// The UI shows a friendly label; we compute the `target` value for Firestore.
  final List<_TargetOption> _options = [
    _TargetOption(label: 'All citizens', value: 'all_citizens', needsId: false),
    _TargetOption(
      label: 'One citizen',
      value: 'specific_citizen',
      needsId: true,
    ),
    _TargetOption(label: 'All workers', value: 'all_workers', needsId: false),
    _TargetOption(label: 'One worker', value: 'specific_worker', needsId: true),
  ];

  String _selectedOption = 'all_citizens';

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _targetIdController.dispose();
    super.dispose();
  }

  /// Universal notification sender used by admin / worker / citizen code.
  Future<void> sendNotification({
    required String title,
    required String message,
    required String sender, // "admin" here
    required String target, // "all_citizens", "all_workers" or userId
  }) async {
    final doc = {
      'title': title,
      'message': message,
      'sender': sender,
      'target': target,
      'timestamp': Timestamp.now(),
      'read': false,
    };

    await FirebaseFirestore.instance.collection('notifications').add(doc);
  }

  /// Handle the form submission: build target value and call sendNotification.
  Future<void> _onSendPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final message = _messageController.text.trim();

    String targetValue;

    final selected = _options.firstWhere((o) => o.value == _selectedOption);

    if (selected.needsId) {
      final id = _targetIdController.text.trim();
      if (id.isEmpty) {
        _showSnack('Please enter the target ID (phone or user id).');
        return;
      }
      // For specific targets, we store the actual id string (citizenId or workerId).
      targetValue = id;
    } else {
      // For broadcast options store the agreed keyword.
      targetValue = selected.value == 'all_citizens'
          ? 'all_citizens'
          : 'all_workers';
    }

    setState(() => _isSending = true);
    try {
      await sendNotification(
        title: title,
        message: message,
        sender: 'admin',
        target: targetValue,
      );
      _showSnack('Notification sent.');
      _titleController.clear();
      _messageController.clear();
      _targetIdController.clear();
    } catch (e) {
      _showSnack('Failed to send notification: $e');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final selectedOpt = _options.firstWhere((o) => o.value == _selectedOption);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin — Send Notification'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter title' : null,
                  ),
                  const SizedBox(height: 12),

                  // Message (multiline)
                  TextFormField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter message'
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // Target selector
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Send to',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedOption,
                    items: _options
                        .map(
                          (o) => DropdownMenuItem(
                            value: o.value,
                            child: Text(o.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedOption = val!;
                        // clear target id when switching to broadcast
                        if (!_options
                            .firstWhere((o) => o.value == _selectedOption)
                            .needsId) {
                          _targetIdController.clear();
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  // ID input only shown when a specific target is selected
                  if (selectedOpt.needsId)
                    Column(
                      children: [
                        TextFormField(
                          controller: _targetIdController,
                          decoration: InputDecoration(
                            labelText: selectedOpt.value == 'specific_worker'
                                ? 'Worker ID / Phone'
                                : 'Citizen ID / Phone',
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.text,
                          validator: (v) {
                            if (selectedOpt.needsId) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Enter target id';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),

                  // Send button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: _isSending
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(_isSending ? 'Sending...' : 'Send'),
                      ),
                      onPressed: _isSending ? null : _onSendPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Quick example buttons (optional helpers)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedOption = 'all_citizens';
                          });
                        },
                        child: const Text('Target: All Citizens'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedOption = 'all_workers';
                          });
                        },
                        child: const Text('Target: All Workers'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple helper class to manage target options in dropdown.
class _TargetOption {
  final String label;
  final String value;
  final bool needsId;
  _TargetOption({
    required this.label,
    required this.value,
    required this.needsId,
  });
}

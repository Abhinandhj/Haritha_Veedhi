import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:harithaveedhi/services/auth_service.dart';

class WorkerLogin extends StatefulWidget {
  final Function(String) onSendOtp;
  final VoidCallback onBack;

  const WorkerLogin({super.key, required this.onSendOtp, required this.onBack});

  @override
  State<WorkerLogin> createState() => _WorkerLoginState();
}

class _WorkerLoginState extends State<WorkerLogin> {
  final TextEditingController mobileController = TextEditingController();
  bool isLoading = false;

  Future<void> sendOtp() async {
    final text = mobileController.text.trim();
    if (!(text.length == 10 && RegExp(r'^\d{10}$').hasMatch(text))) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter a valid 10-digit number")),
        );
      }
      return;
    }

    final full = '+91$text';
    if (mounted) setState(() => isLoading = true);

    try {
      await AuthService.sendOtp(
        phone: full,
        onCodeSent: (String verificationId) {
          if (mounted) widget.onSendOtp(verificationId);
        },
        onError: (String error) {
          if (mounted)
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('OTP Error: $error')));
        },
      );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Send OTP error: $e')));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Worker Login"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: mobileController,
              decoration: const InputDecoration(
                labelText: "Enter mobile number",
                prefixText: "+91 ",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 10,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : sendOtp,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text("Send OTP"),
            ),
          ],
        ),
      ),
    );
  }
}

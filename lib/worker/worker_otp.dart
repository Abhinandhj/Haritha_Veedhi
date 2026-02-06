import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/worker_auth_service.dart';
import 'worker_home.dart';

class WorkerOtp extends StatefulWidget {
  final String phone;
  const WorkerOtp({super.key, required this.phone});

  @override
  State<WorkerOtp> createState() => _WorkerOtpState();
}

class _WorkerOtpState extends State<WorkerOtp> {
  final otpController = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify OTP")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("OTP sent to ${widget.phone}"),
            const SizedBox(height: 20),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Enter OTP"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : verifyOtp,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Verify"),
            ),
          ],
        ),
      ),
    );
  }

  void verifyOtp() async {
    setState(() => loading = true);

    final success =
        await WorkerAuthService.verifyOtp(otpController.text.trim());

    setState(() => loading = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP")),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerHome(
          workerId: widget.phone,
          workerUid: FirebaseAuth.instance.currentUser!.uid,
        ),
      ),
    );
  }
}

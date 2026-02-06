import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:harithaveedhi/services/otp_service.dart';

class CitizenLogin extends StatefulWidget {
  final Function(String) onSendOtp;
  final VoidCallback onBack;

  const CitizenLogin({
    super.key,
    required this.onSendOtp,
    required this.onBack,
  });

  @override
  State<CitizenLogin> createState() => _CitizenLoginState();
}

class _CitizenLoginState extends State<CitizenLogin> {
  final TextEditingController mobileController = TextEditingController();
  final OtpService _otpService = OtpService();
  bool isLoading = false;

  Future<void> sendOtp() async {
    final mobile = mobileController.text.trim();

    if (!(mobile.length == 10 && RegExp(r'^\d{10}$').hasMatch(mobile))) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid 10-digit number')),
        );
      return;
    }

    final fullMobile = '+91$mobile';
    if (mounted) setState(() => isLoading = true);

    try {
      await _otpService.sendOtp(
        phone: fullMobile,
        onCodeSent: (String verificationId) {
          widget.onSendOtp(verificationId);
        },
        onError: (String error) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('OTP Error: $error')));
        },
      );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Send OTP error: $e')),
        );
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
        title: const Text('Citizen Login'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: mobileController,
              decoration: const InputDecoration(
                labelText: 'Enter mobile number',
                prefixText: '+91 ',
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
                  ? const CircularProgressIndicator()
                  : const Text('Send OTP'),
            ),
          ],
        ),
      ),
    );
  }
}

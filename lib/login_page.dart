import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harithaveedhi/screens/admin/admin_home.dart';
import 'package:harithaveedhi/worker/worker_home.dart';
import 'screens/citizen_home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String selectedUser = 'Citizen';

  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  String verificationId = '';
  bool otpSent = false;
  bool loading = false;

  // ✅ CLEAN PHONE FOR FIRESTORE
  String _plainPhone(String phone) {
    phone = phone.trim().replaceAll(" ", "");
    if (phone.startsWith("+91")) phone = phone.substring(3);
    if (phone.startsWith("0")) phone = phone.substring(1);
    return phone;
  }

  // ✅ SAFE ERROR DISPLAY
  void showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ✅ SEND OTP (100% SAFE)
  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.length != 10) {
      showError("Enter valid 10 digit number");
      return;
    }

    if (!mounted) return;
    setState(() => loading = true);

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: "+91$phone",
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        if (!mounted) return;
        setState(() => loading = false);
        showError(e.message ?? "OTP Failed");
      },
      codeSent: (id, _) {
        if (!mounted) return;
        setState(() {
          verificationId = id;
          otpSent = true;
          loading = false;
        });
      },
      codeAutoRetrievalTimeout: (id) {
        verificationId = id;
        if (!mounted) return;
        setState(() => loading = false);
      },
    );
  }

  // ✅ VERIFY OTP + ROLE CHECK (CRASH-PROOF)
  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 6) {
      showError("Enter valid 6 digit OTP");
      return;
    }

    if (!mounted) return;
    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId.trim(),
        smsCode: otpController.text.trim(),
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      final plainPhone = _plainPhone(phoneController.text);
      print("✅ SEARCHING USER WITH PHONE: $plainPhone");

      // Save remember-me info for 30 days
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('remember_phone', plainPhone);
        await prefs.setString('remember_role', selectedUser);
        await prefs.setInt('remember_ts', DateTime.now().millisecondsSinceEpoch);
        await prefs.setString('remember_uid', FirebaseAuth.instance.currentUser?.uid ?? '');
      } catch (e) {
        // ignoring prefs errors - login should still proceed
        print('Prefs save error: $e');
      }

      // ✅ ADMIN LOGIN
      if (selectedUser == "Admin") {
        final doc = await FirebaseFirestore.instance
            .collection("admins")
            .doc(plainPhone)
            .get();

        if (!doc.exists) {
          showError("Not an Admin Number");
          if (!mounted) return;
          setState(() => loading = false);
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AdminDashboard(adminId: plainPhone),
          ),
        );
        return;
      }

      // ✅ WORKER LOGIN
      else if (selectedUser == "Worker") {
        final doc = await FirebaseFirestore.instance
            .collection("workers")
            .doc(plainPhone)
            .get();

        if (!doc.exists) {
          showError("Not a Worker Number");
          if (!mounted) return;
          setState(() => loading = false);
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WorkerHome(
                workerId: plainPhone,
                workerUid: FirebaseAuth.instance.currentUser!.uid),
          ),
        );
        return;
      }

      // ✅ CITIZEN LOGIN
      else {
        final doc = await FirebaseFirestore.instance
            .collection("citizens")
            .doc(plainPhone)
            .get();

        if (!doc.exists) {
          showError("Citizen not registered");
          if (!mounted) return;
          setState(() => loading = false);
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => CitizenHome(citizenId: plainPhone),
          ),
        );
        return;
      }
    } catch (e) {
      showError("Invalid OTP");
    }

    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Login",
                style: TextStyle(fontSize: 24, color: Colors.green),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ["Citizen", "Worker", "Admin"].map((type) {
                  final selected = selectedUser == type;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                      label: Text(type),
                      selected: selected,
                      selectedColor: Colors.green,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black,
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedUser = type;
                          otpSent = false;
                          otpController.clear();
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (otpSent)
                TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Enter OTP",
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: loading ? null : (otpSent ? verifyOtp : sendOtp),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(otpSent ? "Verify OTP" : "Send OTP"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

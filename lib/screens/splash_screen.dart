import 'package:flutter/material.dart';
import 'package:harithaveedhi/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:harithaveedhi/screens/admin/admin_home.dart';
import 'package:harithaveedhi/worker/worker_home.dart';
import 'package:harithaveedhi/screens/citizen_home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  void _navigateToLogin() async {
    await Future.delayed(const Duration(seconds: 2));
try {
      final prefs = await SharedPreferences.getInstance();
      final ts = prefs.getInt('remember_ts') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final thirtyDays = const Duration(days: 30).inMilliseconds;

      if (ts > 0 && (now - ts) <= thirtyDays) {
        final role = prefs.getString('remember_role') ?? 'Citizen';
        final phone = prefs.getString('remember_phone') ?? '';
        final uid = prefs.getString('remember_uid') ?? '';

        if (!mounted) return;

        if (role == 'Admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => AdminDashboard(adminId: phone)),
          );
          return;
        } else if (role == 'Worker') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => WorkerHome(workerId: phone, workerUid: uid)),
          );
          return;
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => CitizenHome(citizenId: phone)),
          );
          return;
        }
      }
    } catch (e) {
      // ignore prefs errors and fall back to login
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png',
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

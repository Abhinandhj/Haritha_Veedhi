import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkerAuthService {
  static String? _verificationId;

  // ✅ SEND OTP
  static Future<String?> sendOtp(String phone) async {
    try {
      // ✅ FIRST CHECK IF WORKER EXISTS & ACTIVE
      final doc = await FirebaseFirestore.instance
          .collection('workers')
          .doc(phone)
          .get();

      if (!doc.exists) {
        return "Worker not registered";
      }

      if (doc['isActive'] != true) {
        return "Worker is blocked";
      }

      if (doc['role'] != "worker") {
        return "Invalid worker role";
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          throw e.message ?? "OTP Failed";
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // ✅ VERIFY OTP
  static Future<bool> verifyOtp(String otp) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      return true;
    } catch (e) {
      return false;
    }
  }
}

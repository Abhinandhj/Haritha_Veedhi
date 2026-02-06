import 'package:firebase_auth/firebase_auth.dart';

class OtpService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;

  Future<void> sendOtp({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? "Verification failed");
        },
        codeSent: (String id, int? resendToken) {
          _verificationId = id;
          onCodeSent(id);
        },
        codeAutoRetrievalTimeout: (String id) {
          _verificationId = id;
        },
      );
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<bool> verifyOtp(String otp) async {
    try {
      if (_verificationId == null) {
        print("Error: verificationId is null");
        return false;
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await _auth.signInWithCredential(credential);
      return true;
    } catch (e) {
      print("Invalid OTP: $e");
      return false;
    }
  }
}

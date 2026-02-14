import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static Future<void> sendNotification({
    required String senderId,
    required String senderRole,
    required String targetId,
    required String targetRole,
    required String title,
    required String message,
    required String receiverRole,
    required String receiverId,
  }) async {
    await FirebaseFirestore.instance.collection('notification').add({
      'senderId': senderId,
      'senderRole': senderRole,
      'targetId': targetId,
      'targetRole': targetRole,
      'title': title,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }
}

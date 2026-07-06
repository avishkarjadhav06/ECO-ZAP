import 'package:cloud_firestore/cloud_firestore.dart';

/// Simple helper service for managing in-app notifications stored in Firestore.
/// This is intentionally lightweight and does not include push logic.
/// All collections and fields are already defined in project spec.
class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Creates a notification document for a particular receiver.
  Future<void> createNotification({
    required String receiverId,
    required String title,
    required String message,
    required String type, // e.g. sos | approval | admin
    String? referenceId,
  }) async {
    await _firestore.collection('notifications').add({
      'receiverId': receiverId,
      'title': title,
      'message': message,
      'type': type,
      'referenceId': referenceId ?? '',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Returns a stream of notifications for the specified user.
  Stream<QuerySnapshot> streamForUser(String userId) {
    return _firestore
        .collection('notifications')
        .where('receiverId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Marks the given notification document as read.
  Future<void> markAsRead(String notificationId) async {
    await _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/notification_service.dart';

/// Service class for admin operations including user approvals and statistics.
/// Follows clean architecture principles by separating business logic from UI.
class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();

  // ============================================================
  // REALTIME STREAMS FOR DASHBOARD COUNTS
  // ============================================================

  /// Stream of total users count (role == 'user')
  Stream<int> streamTotalUsersCount() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'user')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Stream of approved pump owners count
  Stream<int> streamApprovedPumpOwnersCount() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'pump_owner')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Stream of approved fleet owners count
  Stream<int> streamApprovedFleetOwnersCount() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'fleet_owner')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Stream of pending approvals count (pump_owner OR fleet_owner with status == 'pending')
  Stream<int> streamPendingApprovalsCount() {
    return _firestore
        .collection('users')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final role = data['role'] ?? '';
        return role == 'pump_owner' || role == 'fleet_owner';
      }).length;
    });
  }

  /// Stream of rejected owners count
  Stream<int> streamRejectedOwnersCount() {
    return _firestore
        .collection('users')
        .where('status', isEqualTo: 'rejected')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final role = data['role'] ?? '';
        return role == 'pump_owner' || role == 'fleet_owner';
      }).length;
    });
  }

  /// Stream of total SOS requests count
  Stream<int> streamTotalSOSCount() {
    return _firestore
        .collection('sos_requests')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Stream of pending SOS requests count
  Stream<int> streamPendingSOSCount() {
    return _firestore
        .collection('sos_requests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ============================================================
  // APPROVAL OPERATIONS
  // ============================================================

  /// Stream of pending user approvals for pump_owner and fleet_owner
  Stream<QuerySnapshot> streamPendingApprovals() {
    return _firestore
        .collection('users')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Approve a user (pump_owner or fleet_owner)
  /// Uses transaction to ensure data consistency
  Future<void> approveUser(String userId) async {
    try {
      final currentAdmin = _auth.currentUser;
      if (currentAdmin == null) {
        throw Exception('Admin not authenticated');
      }

      final userRef = _firestore.collection('users').doc(userId);

      await _firestore.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) {
          throw Exception('User not found');
        }

        final userData = userSnapshot.data() as Map<String, dynamic>;
        final currentStatus = userData['status'] ?? '';

        if (currentStatus != 'pending') {
          throw Exception('User is not in pending status');
        }

        // Update user status to approved
        transaction.update(userRef, {
          'status': 'approved',
          'approvedAt': FieldValue.serverTimestamp(),
          'approvedBy': currentAdmin.uid,
        });
      });

      // Get user data for notification
      final userDoc = await userRef.get();
      final userData = userDoc.data() as Map<String, dynamic>;
      final userName = userData['name'] ?? userData['fullName'] ?? 'User';

      // Create notification for approved user
      await _notificationService.createNotification(
        receiverId: userId,
        title: 'Account Approved',
        message: 'Congratulations! Your account has been approved by admin. You can now access the dashboard.',
        type: 'approval',
        referenceId: userId,
      );

      print('✅ User $userName approved successfully');
    } catch (e) {
      print('❌ Error approving user: $e');
      rethrow;
    }
  }

  /// Reject a user (pump_owner or fleet_owner)
  Future<void> rejectUser(String userId) async {
    try {
      final currentAdmin = _auth.currentUser;
      if (currentAdmin == null) {
        throw Exception('Admin not authenticated');
      }

      final userRef = _firestore.collection('users').doc(userId);

      await _firestore.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) {
          throw Exception('User not found');
        }

        final userData = userSnapshot.data() as Map<String, dynamic>;
        final currentStatus = userData['status'] ?? '';

        if (currentStatus != 'pending') {
          throw Exception('User is not in pending status');
        }

        // Update user status to rejected
        transaction.update(userRef, {
          'status': 'rejected',
          'approvedAt': FieldValue.serverTimestamp(),
          'approvedBy': currentAdmin.uid,
        });
      });

      // Get user data for notification
      final userDoc = await userRef.get();
      final userData = userDoc.data() as Map<String, dynamic>;
      final userName = userData['name'] ?? userData['fullName'] ?? 'User';

      // Create notification for rejected user
      await _notificationService.createNotification(
        receiverId: userId,
        title: 'Account Rejected',
        message: 'We regret to inform you that your account registration has been rejected. Please contact support for more information.',
        type: 'approval',
        referenceId: userId,
      );

      print('✅ User $userName rejected');
    } catch (e) {
      print('❌ Error rejecting user: $e');
      rethrow;
    }
  }

  // ============================================================
  // UTILITY METHODS
  // ============================================================

  /// Get current admin ID
  String? getCurrentAdminId() {
    return _auth.currentUser?.uid;
  }
}

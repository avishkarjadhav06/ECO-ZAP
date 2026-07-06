import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/notification_service.dart';

/// Service class for managing SOS emergency requests.
/// Handles all Firebase Firestore operations for SOS feature.
class SosService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Sends an SOS emergency request to Firestore.
  ///
  /// Parameters:
  /// - [fuelType]: Type of fuel needed (Petrol, Diesel, CNG)
  /// - [urgency]: Urgency level (Low, Medium, High, Critical)
  /// - [address]: Human-readable address from coordinates
  /// - [latitude]: GPS latitude coordinate
  /// - [longitude]: GPS longitude coordinate
  /// - [notes]: Additional notes or information (optional)
  ///
  /// Throws [Exception] if user is not authenticated or Firestore operation fails.
  final NotificationService _notificationService = NotificationService();

  // Debug method removed - use Firebase Console for permission debugging

  Future<void> sendSOS({
    required String fuelType,
    required String urgency,
    required String address,
    required double latitude,
    required double longitude,
    required String notes,
  }) async {
    try {
      final User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        throw Exception(
            'User not authenticated. Please login to send SOS request.');
      }

      print('==================================================');
      print('📤 FIREBASE WRITE: Creating SOS Request');
      print('User ID: ${currentUser.uid}');
      print('Fuel Type: $fuelType');
      print('Urgency: $urgency');
      print('Location: $address');
      print('==================================================');

      // fetch additional user info to store with request
      final userDoc =
          await _firestore.collection('users').doc(currentUser.uid).get();
      final userData = userDoc.data() as Map<String, dynamic>?;
      final userName = userData?['fullName'] ?? '';
      final userPhone = userData?['phone'] ?? '';

      final DocumentReference sosRef =
          await _firestore.collection('sos_requests').add({
        'userId': currentUser.uid,
        'userName': userName,
        'userPhone': userPhone,
        'fuelType': fuelType,
        'urgency': urgency,
        'notes': notes,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      final String sosId = sosRef.id;

      print('==================================================');
      print('✅ FIREBASE SUCCESS: SOS Request Created');
      print('SOS ID: $sosId');
      print('==================================================');

      // create log entry - wrap in try-catch to prevent permission errors from blocking SOS
      try {
        await _addLog(
          sosId: sosId,
          action: 'created',
          performedBy: currentUser.uid,
          role: userData?['role'] ?? 'user',
        );
      } catch (e) {
        debugPrint('Note: Could not create SOS log (non-critical): $e');
      }

      // notify all approved pump owners - wrap in try-catch to prevent permission errors
      try {
        await _notifyPumpOwners(sosId);
      } catch (e) {
        debugPrint('Note: Could not notify pump owners (non-critical): $e');
      }
    } catch (e) {
      print('==================================================');
      print('❌ FIREBASE ERROR: Failed to Create SOS Request');
      print('Error: ${e.toString()}');
      print('==================================================');
      throw Exception('Failed to send SOS request: ${e.toString()}');
    }
  }

  /// Gets a stream of SOS requests for the current user.
  ///
  /// Returns a stream of QuerySnapshot containing user's SOS requests
  /// ordered by creation date (newest first).
  ///
  /// Throws [Exception] if user is not authenticated.
  Stream<QuerySnapshot> getUserSOSHistory() {
    try {
      final User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        throw Exception(
            'User not authenticated. Please login to view SOS history.');
      }

      return _firestore
          .collection('sos_requests')
          .where('userId', isEqualTo: currentUser.uid)
          .orderBy('createdAt', descending: true)
          .snapshots();
    } catch (e) {
      throw Exception('Failed to fetch SOS history: ${e.toString()}');
    }
  }

  /// Gets the current authenticated user.
  /// Returns null if no user is logged in.
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ------------------------------------------------------------------
  // helper methods for other parts of the app
  // ------------------------------------------------------------------

  // Debug method removed - use Firebase Console for permission debugging

  Stream<QuerySnapshot> streamPendingRequests() {
    return _firestore
        .collection('sos_requests')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .handleError((error) {
      print('==================================================');
      print('❌ FIRESTORE ERROR: Stream Pending SOS Requests');
      print('Error: $error');
      if (error is FirebaseException) {
        print('Code: ${error.code}');
        print('Message: ${error.message}');
      }
      print('==================================================');
      throw error;
    });
  }

  Stream<QuerySnapshot> streamRequestsApprovedByOwner(String ownerId) {
    return _firestore
        .collection('sos_requests')
        .where('approvedBy', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .handleError((error) {
      print('==================================================');
      print('❌ FIRESTORE ERROR: Stream Owner-Approved SOS');
      print('Error: $error');
      if (error is FirebaseException) {
        print('Code: ${error.code}');
        print('Message: ${error.message}');
      }
      print('==================================================');
      throw error;
    });
  }

  Stream<QuerySnapshot> streamAssignedToFleet(String fleetOwnerId) {
    print('==================================================');
    print('📡 FIRESTORE QUERY: Stream Fleet-Assigned SOS');
    print('Fleet Owner ID: $fleetOwnerId');
    print('Query: fleetAssignedTo == $fleetOwnerId');
    print('Note: Showing approved, in_progress statuses (not completed)');
    print('==================================================');
    
    return _firestore
        .collection('sos_requests')
        .where('fleetAssignedTo', isEqualTo: fleetOwnerId)
        .where('status', whereIn: ['approved', 'in_progress'])
        .orderBy('approvedAt', descending: true)
        .snapshots()
        .handleError((error) {
      print('==================================================');
      print('❌ FIRESTORE ERROR: Stream Fleet-Assigned SOS');
      print('Fleet Owner ID: $fleetOwnerId');
      print('Error: $error');
      if (error is FirebaseException) {
        print('Code: ${error.code}');
        print('Message: ${error.message}');
        
        if (error.code == 'failed-precondition') {
          print('');
          print('🔧 FIX REQUIRED: Composite Index Missing');
          print('This query requires a composite index in Firestore.');
          print('');
          print('The error message below should contain a direct link to create the index.');
          print('Click the link to automatically create the required index.');
          print('');
        }
      }
      print('==================================================');
      throw error;
    });
  }

  /// Real-time count of pending SOS requests.
  Stream<int> streamPendingCount() {
    return streamPendingRequests().map((snap) => snap.docs.length);
  }

  /// Approve a pending SOS request using a Firestore transaction.
  /// [fleetOwnerId] may be empty if owner does not assign a fleet immediately.
  Future<void> approveSOS({
    required String sosId,
    required String ownerId,
    required String fleetOwnerId,
  }) async {
    try {
      print('==================================================');
      print('📤 FIREBASE WRITE: Approving SOS Request');
      print('SOS ID: $sosId');
      print('Owner ID: $ownerId');
      print('Fleet Owner ID: ${fleetOwnerId.isEmpty ? "None" : fleetOwnerId}');
      print('==================================================');

      final DocumentReference ref =
          _firestore.collection('sos_requests').doc(sosId);

      await _firestore.runTransaction((tx) async {
        final snapshot = await tx.get(ref);
        if (!snapshot.exists) {
          throw Exception('SOS request not found');
        }
        final data = snapshot.data() as Map<String, dynamic>;
        if ((data['status'] as String).toLowerCase() != 'pending') {
          throw Exception('SOS request already processed');
        }
        tx.update(ref, {
          'status': 'approved',
          'approvedBy': ownerId,
          'approvedAt': FieldValue.serverTimestamp(),
          'fleetAssignedTo': fleetOwnerId,
        });
      });

      print('==================================================');
      print('✅ FIREBASE SUCCESS: SOS Approved');
      print('SOS ID: $sosId');
      print('Status: approved');
      print('ApprovedBy: $ownerId');
      print('FleetAssignedTo: ${fleetOwnerId.isEmpty ? "NONE (not assigned)" : fleetOwnerId}');
      print('==================================================');

      // Verify the update was successful
      final verifyDoc = await _firestore.collection('sos_requests').doc(sosId).get();
      if (verifyDoc.exists) {
        final verifyData = verifyDoc.data() as Map<String, dynamic>;
        print('==================================================');
        print('🔍 VERIFICATION: SOS Document After Approval');
        print('SOS ID: $sosId');
        print('Status in DB: ${verifyData['status']}');
        print('ApprovedBy in DB: ${verifyData['approvedBy']}');
        print('FleetAssignedTo in DB: ${verifyData['fleetAssignedTo']}');
        print('ApprovedAt in DB: ${verifyData['approvedAt']}');
        print('==================================================');
      }

      // after transaction, add log and notifications - wrap in try-catch to prevent errors
      try {
        await _addLog(
          sosId: sosId,
          action: 'approved',
          performedBy: ownerId,
          role: 'pump_owner',
        );
      } catch (e) {
        debugPrint('Note: Could not create approval log (non-critical): $e');
      }

      // notify user about approval - wrap in try-catch
      try {
        final sosDoc = await _firestore.collection('sos_requests').doc(sosId).get();
        final sosData = sosDoc.data() as Map<String, dynamic>?;
        if (sosData != null) {
          final userId = sosData['userId'];
          await _notificationService.createNotification(
            receiverId: userId,
            title: 'SOS Approved',
            message: 'Your SOS request has been approved by a pump owner.',
            type: 'sos',
            referenceId: sosId,
          );

          // notify other pump owners that this SOS is taken
          final ownersQuery = await _firestore
              .collection('users')
              .where('role', isEqualTo: 'pump_owner')
              .where('status', isEqualTo: 'approved')
              .get();
          for (var doc in ownersQuery.docs) {
            if (doc.id == ownerId) continue;
            await _notificationService.createNotification(
              receiverId: doc.id,
              title: 'SOS Taken',
              message: 'An SOS request has been claimed by another pump owner.',
              type: 'sos',
              referenceId: sosId,
            );
          }

          // notify fleet owner if assigned
          if (fleetOwnerId.isNotEmpty) {
            await _notificationService.createNotification(
              receiverId: fleetOwnerId,
              title: 'New SOS Assignment',
              message: 'You have been assigned to an approved SOS request.',
              type: 'sos',
              referenceId: sosId,
            );
          }
        }
      } catch (e) {
        debugPrint('Note: Could not send approval notifications (non-critical): $e');
      }
    } catch (e) {
      print('==================================================');
      print('❌ FIREBASE ERROR: Failed to Approve SOS');
      print('Error: ${e.toString()}');
      print('==================================================');
      rethrow;
    }
  }

  Future<void> _addLog({
    required String sosId,
    required String action,
    required String performedBy,
    required String role,
  }) async {
    await _firestore.collection('sos_logs').add({
      'sosId': sosId,
      'action': action,
      'performedBy': performedBy,
      'role': role,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _notifyPumpOwners(String sosId) async {
    final query = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'pump_owner')
        .where('status', isEqualTo: 'approved')
        .get();
    for (var doc in query.docs) {
      await _notificationService.createNotification(
        receiverId: doc.id,
        title: 'New SOS Request',
        message: 'A new SOS request has been created near you.',
        type: 'sos',
        referenceId: sosId,
      );
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for SOS activity logs
/// Tracks all actions performed on SOS requests
class SosLogModel {
  final String id;
  final String sosId;
  final String action; // created, approved, completed
  final String performedBy;
  final String role;
  final DateTime timestamp;

  SosLogModel({
    required this.id,
    required this.sosId,
    required this.action,
    required this.performedBy,
    required this.role,
    required this.timestamp,
  });

  /// Create SosLogModel from Firestore DocumentSnapshot
  factory SosLogModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SosLogModel(
      id: doc.id,
      sosId: data['sosId'] ?? '',
      action: data['action'] ?? '',
      performedBy: data['performedBy'] ?? '',
      role: data['role'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert SosLogModel to Firestore Map
  Map<String, dynamic> toFirestore() {
    return {
      'sosId': sosId,
      'action': action,
      'performedBy': performedBy,
      'role': role,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

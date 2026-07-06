import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for SOS emergency requests
/// Represents the complete SOS request data structure from Firestore
class SosRequestModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final double latitude;
  final double longitude;
  final String? address;
  final String? fuelType;
  final String? urgency;
  final String? notes;
  final String status; // pending, approved, completed, cancelled, in_progress
  final String? approvedBy;
  final String? fleetAssignedTo;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? completedAt;
  final DateTime? updatedAt;

  SosRequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.latitude,
    required this.longitude,
    this.address,
    this.fuelType,
    this.urgency,
    this.notes,
    required this.status,
    this.approvedBy,
    this.fleetAssignedTo,
    required this.createdAt,
    this.approvedAt,
    this.completedAt,
    this.updatedAt,
  });

  /// Create SosRequestModel from Firestore DocumentSnapshot
  factory SosRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SosRequestModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      address: data['address'],
      fuelType: data['fuelType'],
      urgency: data['urgency'],
      notes: data['notes'],
      status: data['status'] ?? 'pending',
      approvedBy: data['approvedBy'],
      fleetAssignedTo: data['fleetAssignedTo'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert SosRequestModel to Firestore Map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'fuelType': fuelType,
      'urgency': urgency,
      'notes': notes,
      'status': status,
      'approvedBy': approvedBy,
      'fleetAssignedTo': fleetAssignedTo,
      'createdAt': Timestamp.fromDate(createdAt),
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Create a copy with updated fields
  SosRequestModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userPhone,
    double? latitude,
    double? longitude,
    String? address,
    String? fuelType,
    String? urgency,
    String? notes,
    String? status,
    String? approvedBy,
    String? fleetAssignedTo,
    DateTime? createdAt,
    DateTime? approvedAt,
    DateTime? completedAt,
    DateTime? updatedAt,
  }) {
    return SosRequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      fuelType: fuelType ?? this.fuelType,
      urgency: urgency ?? this.urgency,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      fleetAssignedTo: fleetAssignedTo ?? this.fleetAssignedTo,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get status badge color
  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'approved':
        return const Color(0xFF66BB6A); // Green
      case 'completed':
        return const Color(0xFF42A5F5); // Blue
      case 'cancelled':
        return const Color(0xFFEF5350); // Red
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  /// Get formatted time ago string
  String getTimeAgo() {
    final difference = DateTime.now().difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

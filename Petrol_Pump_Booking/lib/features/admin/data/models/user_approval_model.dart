import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for user approval data
/// Represents user data for admin approval process
class UserApprovalModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // pump_owner, fleet_owner
  final String status; // pending, approved, rejected
  final bool isActive;
  final String fcmToken;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? approvedBy;

  UserApprovalModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.isActive,
    required this.fcmToken,
    required this.createdAt,
    this.approvedAt,
    this.approvedBy,
  });

  /// Create UserApprovalModel from Firestore DocumentSnapshot
  factory UserApprovalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserApprovalModel(
      id: doc.id,
      name: data['name'] ?? data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? '',
      status: data['status'] ?? 'pending',
      isActive: data['isActive'] ?? true,
      fcmToken: data['fcmToken'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      approvedBy: data['approvedBy'],
    );
  }

  /// Convert UserApprovalModel to Firestore Map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'fullName': name, // Also save as fullName for consistency
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'isActive': isActive,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'approvedBy': approvedBy,
    };
  }

  /// Get role display name
  String getRoleDisplayName() {
    switch (role.toLowerCase()) {
      case 'pump_owner':
        return 'Pump Owner';
      case 'fleet_owner':
        return 'Fleet Owner';
      case 'user':
        return 'User';
      case 'admin':
        return 'Admin';
      default:
        return role;
    }
  }

  /// Get status badge color
  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'approved':
        return const Color(0xFF66BB6A); // Green
      case 'rejected':
        return const Color(0xFFEF5350); // Red
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  /// Create a copy with updated fields
  UserApprovalModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? status,
    bool? isActive,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? approvedAt,
    String? approvedBy,
  }) {
    return UserApprovalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      approvedBy: approvedBy ?? this.approvedBy,
    );
  }
}

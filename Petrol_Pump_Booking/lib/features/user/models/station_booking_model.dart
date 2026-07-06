import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for station bookings (Fuel/EV/CNG)
class StationBookingModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String stationId;
  final String stationName;
  final String type; // fuel, ev, cng
  final String? fuelType; // petrol, diesel (for fuel bookings)
  final double? quantity; // liters (for fuel/cng bookings)
  final DateTime? bookingDate; // for ev bookings
  final String? bookingTime; // for ev bookings
  final String status; // pending, approved, completed, rejected
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? completedAt;

  StationBookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.stationId,
    required this.stationName,
    required this.type,
    this.fuelType,
    this.quantity,
    this.bookingDate,
    this.bookingTime,
    required this.status,
    required this.createdAt,
    this.approvedAt,
    this.completedAt,
  });

  /// Create from Firestore document
  factory StationBookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StationBookingModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      stationId: data['stationId'] ?? '',
      stationName: data['stationName'] ?? '',
      type: data['type'] ?? '',
      fuelType: data['fuelType'],
      quantity: data['quantity']?.toDouble(),
      bookingDate: (data['bookingDate'] as Timestamp?)?.toDate(),
      bookingTime: data['bookingTime'],
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'stationId': stationId,
      'stationName': stationName,
      'type': type,
      'fuelType': fuelType,
      'quantity': quantity,
      'bookingDate': bookingDate != null ? Timestamp.fromDate(bookingDate!) : null,
      'bookingTime': bookingTime,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }
}

/// Model for fuel/charging station
class StationModel {
  final String id;
  final String name;
  final String type; // petrol, ev, cng
  final double latitude;
  final double longitude;
  final String address;
  final double? distance; // calculated distance from user

  StationModel({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.distance,
  });

  /// Create from Firestore document
  factory StationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StationModel(
      id: doc.id,
      name: data['name'] ?? '',
      type: data['type'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      address: data['address'] ?? '',
    );
  }

  /// Create copy with distance
  StationModel copyWith({double? distance}) {
    return StationModel(
      id: id,
      name: name,
      type: type,
      latitude: latitude,
      longitude: longitude,
      address: address,
      distance: distance ?? this.distance,
    );
  }

  /// Get formatted distance
  String getFormattedDistance() {
    if (distance == null) return '';
    if (distance! < 1) {
      return '${(distance! * 1000).toStringAsFixed(0)} m';
    }
    return '${distance!.toStringAsFixed(1)} km';
  }
}

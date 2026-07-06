/// Model class for SOS requests
class SOSModel {
  final String id;
  final String title;
  final String location;
  final String customerId;
  final String customerName;
  final SOSStatus status;
  final DateTime createdAt;
  final double? latitude;
  final double? longitude;

  SOSModel({
    required this.id,
    required this.title,
    required this.location,
    required this.customerId,
    required this.customerName,
    required this.status,
    required this.createdAt,
    this.latitude,
    this.longitude,
  });

  // Convert from JSON (for API integration)
  factory SOSModel.fromJson(Map<String, dynamic> json) {
    return SOSModel(
      id: json['id'] as String,
      title: json['title'] as String,
      location: json['location'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      status: SOSStatus.values.firstWhere(
        (e) => e.toString() == 'SOSStatus.${json['status']}',
        orElse: () => SOSStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      latitude: json['latitude'] as double?,
      longitude: json['longitude'] as double?,
    );
  }

  // Convert to JSON (for API integration)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'customerId': customerId,
      'customerName': customerName,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Create a copy with updated fields
  SOSModel copyWith({
    String? id,
    String? title,
    String? location,
    String? customerId,
    String? customerName,
    SOSStatus? status,
    DateTime? createdAt,
    double? latitude,
    double? longitude,
  }) {
    return SOSModel(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

enum SOSStatus {
  pending,
  inProgress,
  resolved,
  cancelled,
}

/// Model class for booking data
class BookingModel {
  final String id;
  final String bookingType;
  final String customerName;
  final String customerId;
  final String time;
  final String amount;
  final BookingStatus status;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.bookingType,
    required this.customerName,
    required this.customerId,
    required this.time,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  // Convert from JSON (for API integration)
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      bookingType: json['bookingType'] as String,
      customerName: json['customerName'] as String,
      customerId: json['customerId'] as String,
      time: json['time'] as String,
      amount: json['amount'] as String,
      status: BookingStatus.values.firstWhere(
        (e) => e.toString() == 'BookingStatus.${json['status']}',
        orElse: () => BookingStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Convert to JSON (for API integration)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingType': bookingType,
      'customerName': customerName,
      'customerId': customerId,
      'time': time,
      'amount': amount,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create a copy with updated fields
  BookingModel copyWith({
    String? id,
    String? bookingType,
    String? customerName,
    String? customerId,
    String? time,
    String? amount,
    BookingStatus? status,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      bookingType: bookingType ?? this.bookingType,
      customerName: customerName ?? this.customerName,
      customerId: customerId ?? this.customerId,
      time: time ?? this.time,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum BookingStatus {
  pending,
  approved,
  completed,
  rejected,
}

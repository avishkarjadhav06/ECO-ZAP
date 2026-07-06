/// Model class for revenue data
class RevenueModel {
  final String id;
  final String category;
  final double amount;
  final DateTime date;

  RevenueModel({
    required this.id,
    required this.category,
    required this.amount,
    required this.date,
  });

  // Convert from JSON (for API integration)
  factory RevenueModel.fromJson(Map<String, dynamic> json) {
    return RevenueModel(
      id: json['id'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );
  }

  // Convert to JSON (for API integration)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }

  // Display formatted amount
  String get displayAmount => '₹${amount.toStringAsFixed(0)}';
}

/// Model for aggregated revenue statistics
class RevenueStats {
  final double totalRevenue;
  final double petrolSales;
  final double dieselSales;
  final double cngSales;
  final double evChargingSales;
  final double growthPercentage;

  RevenueStats({
    required this.totalRevenue,
    required this.petrolSales,
    required this.dieselSales,
    required this.cngSales,
    required this.evChargingSales,
    required this.growthPercentage,
  });

  factory RevenueStats.fromJson(Map<String, dynamic> json) {
    return RevenueStats(
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      petrolSales: (json['petrolSales'] as num).toDouble(),
      dieselSales: (json['dieselSales'] as num).toDouble(),
      cngSales: (json['cngSales'] as num).toDouble(),
      evChargingSales: (json['evChargingSales'] as num).toDouble(),
      growthPercentage: (json['growthPercentage'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRevenue': totalRevenue,
      'petrolSales': petrolSales,
      'dieselSales': dieselSales,
      'cngSales': cngSales,
      'evChargingSales': evChargingSales,
      'growthPercentage': growthPercentage,
    };
  }
}

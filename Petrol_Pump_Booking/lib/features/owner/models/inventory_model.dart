/// Model class for inventory items
class InventoryModel {
  final String id;
  final String itemName;
  final String quantity;
  final String unit;
  final DateTime lastUpdated;

  InventoryModel({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.lastUpdated,
  });

  // Convert from JSON (for API integration)
  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: json['id'] as String,
      itemName: json['itemName'] as String,
      quantity: json['quantity'] as String,
      unit: json['unit'] as String,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  // Convert to JSON (for API integration)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemName': itemName,
      'quantity': quantity,
      'unit': unit,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // Create a copy with updated fields
  InventoryModel copyWith({
    String? id,
    String? itemName,
    String? quantity,
    String? unit,
    DateTime? lastUpdated,
  }) {
    return InventoryModel(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  // Display formatted quantity with unit
  String get displayQuantity => '$quantity $unit';
}

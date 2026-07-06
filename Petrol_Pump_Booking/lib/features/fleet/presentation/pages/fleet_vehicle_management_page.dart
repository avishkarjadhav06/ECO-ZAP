import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet Vehicle Management Page
/// Shows list of vehicles in the fleet
class FleetVehicleManagementPage extends StatelessWidget {
  const FleetVehicleManagementPage({Key? key}) : super(key: key);

  // Dummy vehicle data
  final List<Map<String, String>> vehicles = const [
    {
      'name': 'Tata Ace',
      'registration': 'MH-01-AB-1234',
      'fuelType': 'Diesel',
      'status': 'Active',
    },
    {
      'name': 'Mahindra Bolero Pickup',
      'registration': 'MH-01-CD-5678',
      'fuelType': 'Diesel',
      'status': 'Active',
    },
    {
      'name': 'Ashok Leyland Dost',
      'registration': 'MH-01-EF-9012',
      'fuelType': 'Diesel',
      'status': 'Maintenance',
    },
    {
      'name': 'Maruti Eeco CNG',
      'registration': 'MH-01-GH-3456',
      'fuelType': 'CNG',
      'status': 'Active',
    },
    {
      'name': 'Tata 407',
      'registration': 'MH-01-IJ-7890',
      'fuelType': 'Diesel',
      'status': 'Active',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Vehicle Management"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        itemCount: vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];
          return _buildVehicleCard(vehicle);
        },
      ),
    );
  }

  Widget _buildVehicleCard(Map<String, String> vehicle) {
    final status = vehicle['status'] ?? 'Unknown';
    final isActive = status.toLowerCase() == 'active';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(OwnerColors.cardPadding),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: OwnerColors.customerBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_shipping,
              color: OwnerColors.customerBlue,
              size: 32,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle['name'] ?? 'Unknown Vehicle',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: OwnerColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  vehicle['registration'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                    color: OwnerColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.local_gas_station,
                      size: 14,
                      color: OwnerColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      vehicle['fuelType'] ?? 'N/A',
                      style: const TextStyle(
                        fontSize: 12,
                        color: OwnerColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isActive
                  ? OwnerColors.successGreen.withOpacity(0.1)
                  : OwnerColors.sosOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? OwnerColors.successGreen
                    : OwnerColors.sosOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

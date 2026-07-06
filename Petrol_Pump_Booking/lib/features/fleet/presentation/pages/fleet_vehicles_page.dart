import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet Vehicles page displaying all vehicles in the fleet
/// 
/// Features:
/// - List of all vehicles with status
/// - Add new vehicle button
/// - Vehicle details navigation
class FleetVehiclesPage extends StatelessWidget {
  const FleetVehiclesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Demo vehicle data
    final vehicles = [
      {
        "name": "Truck - MH01AB1234",
        "fuel": "Diesel",
        "status": "Active",
        "icon": Icons.local_shipping,
        "statusColor": OwnerColors.successGreen,
      },
      {
        "name": "Truck - MH01CD5678",
        "fuel": "CNG",
        "status": "Active",
        "icon": Icons.local_shipping,
        "statusColor": OwnerColors.successGreen,
      },
      {
        "name": "Car - MH02EF9012",
        "fuel": "Petrol",
        "status": "Maintenance",
        "icon": Icons.directions_car,
        "statusColor": OwnerColors.sosOrange,
      },
      {
        "name": "Truck - MH03GH3456",
        "fuel": "Diesel",
        "status": "Active",
        "icon": Icons.local_shipping,
        "statusColor": OwnerColors.successGreen,
      },
      {
        "name": "Van - MH04IJ7890",
        "fuel": "CNG",
        "status": "Active",
        "icon": Icons.airport_shuttle,
        "statusColor": OwnerColors.successGreen,
      },
    ];

    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Fleet Vehicles"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Navigate to add vehicle page
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Add Vehicle - Coming Soon")),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        itemCount: vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: OwnerColors.elementSpacing),
            child: Container(
              decoration: BoxDecoration(
                color: OwnerColors.backgroundWhite,
                borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                boxShadow: OwnerColors.standardShadow,
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: OwnerColors.cardPadding,
                  vertical: OwnerColors.elementSpacing,
                ),
                leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: OwnerColors.primaryGreen.withOpacity(0.1),
                  child: Icon(
                    vehicle["icon"] as IconData,
                    color: OwnerColors.primaryGreen,
                    size: 28,
                  ),
                ),
                title: Text(
                  vehicle["name"] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: OwnerColors.textPrimary,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: OwnerColors.smallSpacing),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_gas_station,
                        size: 16,
                        color: OwnerColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        vehicle["fuel"] as String,
                        style: const TextStyle(
                          color: OwnerColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: OwnerColors.sectionSpacing),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: OwnerColors.smallSpacing,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (vehicle["statusColor"] as Color).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(OwnerColors.smallBorderRadius),
                        ),
                        child: Text(
                          vehicle["status"] as String,
                          style: TextStyle(
                            color: vehicle["statusColor"] as Color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: OwnerColors.textSecondary,
                ),
                onTap: () {
                  // TODO: Navigate to vehicle details
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("View details: ${vehicle["name"]}"),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

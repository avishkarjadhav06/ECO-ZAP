import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet Bookings page for managing bulk fuel bookings
/// 
/// Features:
/// - List of bulk bookings
/// - Booking details (vehicles, time, amount)
/// - Add new booking button
class FleetBookingsPage extends StatelessWidget {
  const FleetBookingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Demo booking data
    final bookings = [
      {
        "title": "Bulk CNG Booking",
        "vehicles": "5 vehicles",
        "time": "Tomorrow 9:00 AM",
        "amount": "₹2,500",
        "station": "Green CNG Station, Vashi",
        "icon": Icons.local_gas_station,
        "statusColor": OwnerColors.primaryGreen,
      },
      {
        "title": "EV Charging Slots",
        "vehicles": "3 vehicles",
        "time": "Today 6:00 PM",
        "amount": "₹1,800",
        "station": "EV Hub, Powai",
        "icon": Icons.ev_station,
        "statusColor": OwnerColors.customerBlue,
      },
      {
        "title": "Diesel Refueling",
        "vehicles": "8 vehicles",
        "time": "Today 2:00 PM",
        "amount": "₹5,200",
        "station": "Highway Diesel Point, Panvel",
        "icon": Icons.local_gas_station,
        "statusColor": OwnerColors.primaryGreen,
      },
      {
        "title": "Bulk Petrol Booking",
        "vehicles": "4 vehicles",
        "time": "Tomorrow 11:00 AM",
        "amount": "₹3,100",
        "station": "City Fuel Station, Andheri",
        "icon": Icons.local_gas_station,
        "statusColor": OwnerColors.primaryGreen,
      },
    ];

    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Bulk Bookings"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Navigate to add booking page
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Add Booking - Coming Soon")),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: bookings.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: 80,
                    color: OwnerColors.iconLight,
                  ),
                  SizedBox(height: OwnerColors.sectionSpacing),
                  Text(
                    "No bookings yet",
                    style: TextStyle(
                      fontSize: 18,
                      color: OwnerColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: OwnerColors.smallSpacing),
                  Text(
                    "Tap + to create your first booking",
                    style: TextStyle(
                      fontSize: 14,
                      color: OwnerColors.textLight,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(OwnerColors.pagePadding),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: OwnerColors.sectionSpacing),
                  child: Container(
                    decoration: BoxDecoration(
                      color: OwnerColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                      boxShadow: OwnerColors.standardShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(OwnerColors.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: (booking["statusColor"] as Color)
                                    .withOpacity(0.1),
                                child: Icon(
                                  booking["icon"] as IconData,
                                  color: booking["statusColor"] as Color,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: OwnerColors.elementSpacing),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      booking["title"] as String,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: OwnerColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      booking["vehicles"] as String,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: OwnerColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                booking["amount"] as String,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: OwnerColors.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: OwnerColors.sectionSpacing),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 16,
                                color: OwnerColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                booking["time"] as String,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: OwnerColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: OwnerColors.smallSpacing),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: OwnerColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  booking["station"] as String,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: OwnerColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: OwnerColors.sectionSpacing),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  // TODO: View booking details
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("View Details - Coming Soon"),
                                    ),
                                  );
                                },
                                child: const Text("View Details"),
                              ),
                              const SizedBox(width: OwnerColors.smallSpacing),
                              ElevatedButton(
                                onPressed: () {
                                  // TODO: Modify booking
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Modify Booking - Coming Soon"),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: OwnerColors.primaryGreen,
                                  foregroundColor: OwnerColors.textWhite,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                                  ),
                                ),
                                child: const Text("Modify"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

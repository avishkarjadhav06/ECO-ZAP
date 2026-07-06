import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';
import 'fleet_dashboard_page.dart';
import 'fleet_vehicles_page.dart';
import 'fleet_bookings_page.dart';
import 'fleet_profile_page.dart';

/// Main navigation page for fleet owners with bottom navigation bar
/// 
/// Provides navigation between:
/// - Home (Dashboard)
/// - Vehicles
/// - Bookings
/// - Profile
class FleetMainPage extends StatefulWidget {
  const FleetMainPage({Key? key}) : super(key: key);

  @override
  State<FleetMainPage> createState() => _FleetMainPageState();
}

class _FleetMainPageState extends State<FleetMainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const FleetDashboardPage(),
    const FleetVehiclesPage(),
    const FleetBookingsPage(),
    FleetProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: OwnerColors.backgroundWhite,
          boxShadow: [
            BoxShadow(
              color: OwnerColors.shadowLight.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: OwnerColors.primaryGreen,
          unselectedItemColor: OwnerColors.textSecondary,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          backgroundColor: OwnerColors.backgroundWhite,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              activeIcon: Icon(Icons.local_shipping),
              label: "Vehicles",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.book_outlined),
              activeIcon: Icon(Icons.book),
              label: "Bookings",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}

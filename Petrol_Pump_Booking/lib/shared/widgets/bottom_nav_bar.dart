import 'package:flutter/material.dart';
import 'package:petrol_pump_booking/features/user/presentation/pages/user_bookings_page.dart';
import 'package:petrol_pump_booking/features/user/presentation/pages/user_dashboard_page.dart';
import 'package:petrol_pump_booking/features/user/presentation/pages/user_profile_page.dart';
import 'package:petrol_pump_booking/features/user/presentation/pages/user_stations_page.dart';

/// Main navigation widget with bottom navigation bar.
class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

/// State for bottom navigation bar managing page navigation.
class _BottomNavBarState extends State<BottomNavBar> {
  int _index = 0;

  /// Builds the scaffold with bottom navigation and page content.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final pages = <Widget>[
      const DashboardPage(),
      const StationsPage(),
      const BookingsPage(),
      ProfilePage(),
    ];

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.bottomNavigationBarTheme.backgroundColor,
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        selectedItemColor: theme.bottomNavigationBarTheme.selectedItemColor,
        unselectedItemColor: theme.bottomNavigationBarTheme.unselectedItemColor,
        showUnselectedLabels: true,
        onTap: (value) {
          setState(() {
            _index = value;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Stations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      body: pages[_index],
    );
  }
}

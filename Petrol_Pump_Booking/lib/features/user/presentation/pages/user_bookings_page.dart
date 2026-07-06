import 'package:flutter/material.dart';
import 'user_cng_bookings_page.dart';
import 'user_ev_charging_bookings_page.dart';
import 'user_my_bookings_page.dart';

/// Page displaying bookings with tabs for different booking types.
class BookingsPage extends StatefulWidget {
  final int initialIndex;
  final bool showBackButton;
  
  const BookingsPage({
    super.key,
    this.initialIndex = 0,
    this.showBackButton = false,
  });

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

/// State for bookings page managing tab navigation.
class _BookingsPageState extends State<BookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Builds the bookings page with tab bar.
  @override
  Widget build(BuildContext context) {
    const Color greenColor = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () {
                  Navigator.pop(context);
                },
              )
            : null,
        title: const Text(
          "Bookings",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: greenColor,
          labelColor: greenColor,
          unselectedLabelColor: Colors.black54,
          tabs: const [
            Tab(
              icon: Icon(Icons.local_gas_station),
              text: "CNG",
            ),
            Tab(
              icon: Icon(Icons.electric_car),
              text: "EV Charging",
            ),
            Tab(
              icon: Icon(Icons.history),
              text: "My Bookings",
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          CngBookingsPage(),
          EvChargingBookingsPage(),
          MyBookingsPage(),
        ],
      ),
    );
  }
}

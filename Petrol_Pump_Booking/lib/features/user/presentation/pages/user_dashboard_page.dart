import 'package:flutter/material.dart';
import 'user_news_page.dart';
import 'user_stations_page.dart';
import 'user_bookings_page.dart';
import '../../../sos/presentation/pages/sos_emergency_page.dart';
import 'user_notifications_page.dart';

/// Main dashboard page displaying quick actions and activity overview.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  /// Builds the dashboard page with greeting and quick actions.
  @override
  Widget build(BuildContext context) {
    const Color greenColor = Color(0xFF2E7D32);
    const Color lightGreen = Color(0xFFE6F2E8);
    const Color blueLight = Color(0xFFE3F2FD);
    const Color redLight = Color(0xFFFFEBEE);
    const Color orangeLight = Color(0xFFFFF3E0);

    return _homeBody(
        context, greenColor, lightGreen, blueLight, redLight, orangeLight);
  }

  /// Builds the main dashboard body with all sections.
  Widget _homeBody(
    BuildContext context,
    Color greenColor,
    Color lightGreen,
    Color blueLight,
    Color redLight,
    Color orangeLight,
  ) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Dashboard",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UserNotificationsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back!",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Hello, pruthvirajpawar.sits.entc",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: lightGreen,
                    child: Icon(
                      Icons.local_gas_station,
                      color: greenColor,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StationsPage(),
                        ),
                      );
                    },
                    child: _quickCard(
                      icon: Icons.location_on,
                      bgColor: blueLight,
                      iconColor: Colors.blue,
                      title: "Find Stations",
                      subtitle: "Nearby fuel stations",
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SosEmergencyPage(),
                        ),
                      );
                    },
                    child: _quickCard(
                      icon: Icons.close,
                      bgColor: redLight,
                      iconColor: Colors.red,
                      title: "SOS Request",
                      subtitle: "Emergency fuel",
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookingsPage(
                            initialIndex: 0,
                            showBackButton: true,
                          ),
                        ),
                      );
                    },
                    child: _quickCard(
                      icon: Icons.local_gas_station,
                      bgColor: lightGreen,
                      iconColor: greenColor,
                      title: "Book CNG",
                      subtitle: "Reserve CNG slot",
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookingsPage(
                            initialIndex: 1,
                            showBackButton: true,
                          ),
                        ),
                      );
                    },
                    child: _quickCard(
                      icon: Icons.electric_car,
                      bgColor: lightGreen,
                      iconColor: greenColor,
                      title: "Book EV Charging",
                      subtitle: "Reserve charger",
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              "Recent Activity",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  _activityTile(
                    icon: Icons.check,
                    iconBg: lightGreen,
                    iconColor: greenColor,
                    title: "CNG Booking Completed",
                    subtitle: "Shell Station - ₹500",
                  ),
                  const Divider(height: 1),
                  _activityTile(
                    icon: Icons.more_horiz,
                    iconBg: orangeLight,
                    iconColor: Colors.orange,
                    title: "EV Charging Booked",
                    subtitle: "Tomorrow 2:00 PM",
                  ),
                  const Divider(height: 1),
                  _activityTile(
                    icon: Icons.more_horiz,
                    iconBg: orangeLight,
                    iconColor: Colors.orange,
                    title: "SOS Request Pending",
                    subtitle: "5 mins ago",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Fuel News",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: fuelNewsList.length,
                itemBuilder: (context, index) {
                  final news = fuelNewsList[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NewsPage(),
                          ),
                        );
                      },
                      child: _NewsCard(
                        title: news.title,
                        subtitle: news.subtitle,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Builds a quick action card widget.
  Widget _quickCard({
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      height: 125,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: bgColor,
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an activity list tile widget.
  Widget _activityTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: iconBg,
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black54,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.black,
      ),
    );
  }
}

/// Widget for displaying news card in dashboard.
class _NewsCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _NewsCard({
    required this.title,
    required this.subtitle,
  });

  /// Builds the news card widget.
  @override
  Widget build(BuildContext context) {
    const Color lightGreen = Color(0xFFE6F2E8);
    const Color greenColor = Color(0xFF2E7D32);

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 105,
            decoration: const BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.article,
                color: greenColor,
                size: 30,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

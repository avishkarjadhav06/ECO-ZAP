import 'package:flutter/material.dart';
import 'widgets/dashboard_styled_card.dart';

/// Services performance tab showing service analytics.
/// 
/// Design System (matching Dashboard):
/// - Background: Colors.white
/// - Cards: White with borderRadius 18, shadow black12
/// - Primary Green: Color(0xFF2E7D32)
/// - Padding: 20px cards, 16px margins
/// - Typography: 22px titles, 13px subtitles
class ServicesTab extends StatelessWidget {
  const ServicesTab({Key? key}) : super(key: key);
  
  // Dashboard design tokens
  static const Color greenColor = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE6F2E8);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Distribution
            const Text(
              "Service Distribution",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildServiceCard(
                  title: "Fuel Dispensing",
                  percentage: "72%",
                  icon: Icons.local_gas_station,
                  color: Colors.orange,
                ),
                _buildServiceCard(
                  title: "CNG Service",
                  percentage: "18%",
                  icon: Icons.propane_tank,
                  color: Colors.blue,
                ),
                _buildServiceCard(
                  title: "EV Charging",
                  percentage: "8%",
                  icon: Icons.ev_station,
                  color: greenColor,
                ),
                _buildServiceCard(
                  title: "SOS Response",
                  percentage: "2%",
                  icon: Icons.warning,
                  color: Colors.red,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              "Average Wait Time",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildWaitTimeCard(
              title: "Petrol/Diesel",
              time: "3.2 min",
              icon: Icons.local_gas_station,
              color: Colors.orange,
            ),
            
            const SizedBox(height: 12),
            
            _buildWaitTimeCard(
              title: "CNG Service",
              time: "5.8 min",
              icon: Icons.propane_tank,
              color: Colors.blue,
            ),
            
            const SizedBox(height: 12),
            
            _buildWaitTimeCard(
              title: "EV Charging",
              time: "25 min",
              icon: Icons.ev_station,
              color: greenColor,
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              "Service Performance",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildPerformanceCard(
              title: "Service Quality Rating",
              value: "4.6/5.0",
              icon: Icons.star,
              color: Colors.orange,
            ),
            
            const SizedBox(height: 12),
            
            _buildPerformanceCard(
              title: "Total Services Today",
              value: "127",
              icon: Icons.check_circle,
              color: greenColor,
            ),
            
            const SizedBox(height: 12),
            
            _buildPerformanceCard(
              title: "Customer Complaints",
              value: "3",
              icon: Icons.report_problem,
              color: Colors.red,
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              "Recent Services",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildRecentServicesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String percentage,
    required IconData icon,
    required Color color,
  }) {
    return DashboardStyledCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            percentage,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitTimeCard({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return DashboardStyledCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              "Avg",
              style: TextStyle(
                color: greenColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return DashboardStyledCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentServicesList() {
    final services = [
      {"type": "Petrol Fill", "customer": "MH-12-AB-1234", "time": "10 min ago", "icon": Icons.local_gas_station, "color": Colors.orange},
      {"type": "CNG Service", "customer": "MH-12-CD-5678", "time": "25 min ago", "icon": Icons.propane_tank, "color": Colors.blue},
      {"type": "EV Charging", "customer": "MH-12-EF-9012", "time": "45 min ago", "icon": Icons.ev_station, "color": greenColor},
      {"type": "Diesel Fill", "customer": "MH-12-GH-3456", "time": "1 hour ago", "icon": Icons.local_gas_station, "color": Colors.purple},
    ];

    return Column(
      children: services.map((service) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: (service["color"] as Color).withOpacity(0.1),
              child: Icon(
                service["icon"] as IconData,
                color: service["color"] as Color,
                size: 20,
              ),
            ),
            title: Text(
              service["type"] as String,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              service["customer"] as String,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            trailing: Text(
              service["time"] as String,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

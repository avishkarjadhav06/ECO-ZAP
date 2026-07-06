import 'package:flutter/material.dart';
import 'widgets/dashboard_styled_card.dart';

/// Customers performance tab showing customer analytics.
/// 
/// Design System (matching Dashboard):
/// - Background: Colors.white
/// - Cards: White with borderRadius 18, shadow black12
/// - Primary Green: Color(0xFF2E7D32)
/// - Padding: 20px cards, 16px margins
/// - Typography: 22px titles, 13px subtitles
class CustomersTab extends StatelessWidget {
  const CustomersTab({Key? key}) : super(key: key);
  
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
            // Total Customers Card
            _buildTotalCustomersCard(),
            
            const SizedBox(height: 20),
            
            const Text(
              "Customer Breakdown",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Customer Stats Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildCustomerCard(
                  title: "Regular Customers",
                  count: "142",
                  percentage: "68%",
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                _buildCustomerCard(
                  title: "New Customers",
                  count: "53",
                  percentage: "25%",
                  icon: Icons.person_add,
                  color: greenColor,
                ),
                _buildCustomerCard(
                  title: "Fleet Customers",
                  count: "12",
                  percentage: "5.7%",
                  icon: Icons.local_shipping,
                  color: Colors.orange,
                ),
                _buildCustomerCard(
                  title: "Premium Members",
                  count: "8",
                  percentage: "3.8%",
                  icon: Icons.workspace_premium,
                  color: Colors.purple,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              "Customer Insights",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildInsightCard(
              title: "Average Visit Frequency",
              value: "2.4 times/week",
              icon: Icons.calendar_today,
              color: Colors.blue,
            ),
            
            const SizedBox(height: 12),
            
            _buildInsightCard(
              title: "Customer Satisfaction",
              value: "4.7/5.0",
              icon: Icons.star,
              color: Colors.orange,
            ),
            
            const SizedBox(height: 12),
            
            _buildInsightCard(
              title: "Average Spending",
              value: "₹850/visit",
              icon: Icons.attach_money,
              color: greenColor,
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              "Top Customers",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildTopCustomersList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCustomersCard() {
    return DashboardStyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: lightGreen,
                child: const Icon(
                  Icons.people,
                  color: greenColor,
                  size: 20,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  "This Month",
                  style: TextStyle(
                    color: greenColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "Total Customers",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "215",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.arrow_upward,
                      color: greenColor,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      "12.5%",
                      style: TextStyle(
                        color: greenColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "vs last month",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard({
    required String title,
    required String count,
    required String percentage,
    required IconData icon,
    required Color color,
  }) {
    return DashboardStyledCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(
                  icon,
                  color: color,
                  size: 16,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  percentage,
                  style: const TextStyle(
                    color: greenColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            count,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard({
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

  Widget _buildTopCustomersList() {
    final customers = [
      {"name": "Rajesh Kumar", "visits": "24", "spent": "₹18,400", "icon": Icons.person, "color": Colors.blue},
      {"name": "Priya Sharma", "visits": "18", "spent": "₹14,200", "icon": Icons.person, "color": Colors.purple},
      {"name": "Amit Patel", "visits": "15", "spent": "₹12,800", "icon": Icons.person, "color": Colors.orange},
      {"name": "Sneha Reddy", "visits": "12", "spent": "₹9,600", "icon": Icons.person, "color": greenColor},
    ];

    return Column(
      children: customers.map((customer) {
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
              backgroundColor: (customer["color"] as Color).withOpacity(0.1),
              child: Icon(
                customer["icon"] as IconData,
                color: customer["color"] as Color,
                size: 20,
              ),
            ),
            title: Text(
              customer["name"] as String,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              "${customer["visits"]} visits",
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            trailing: Text(
              customer["spent"] as String,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';
import 'widgets/dashboard_styled_card.dart';

/// Revenue performance tab showing detailed revenue breakdown.
/// 
/// Design System (matching Dashboard):
/// - Background: Colors.white
/// - Cards: White with borderRadius 18, shadow black12
/// - Primary Green: Color(0xFF2E7D32)
/// - Padding: 20px cards, 16px margins
/// - Typography: 22px titles, 13px subtitles
class RevenueTab extends StatelessWidget {
  const RevenueTab({Key? key}) : super(key: key);
  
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
            // Total Revenue Card
            _buildTotalRevenueCard(),
            
            const SizedBox(height: 20),
            
            const Text(
              "Revenue Breakdown",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Revenue Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildRevenueCard(
                  title: "Petrol Sales",
                  amount: "₹1,20,000",
                  percentage: "+15%",
                  icon: Icons.local_gas_station,
                  color: Colors.orange,
                ),
                _buildRevenueCard(
                  title: "Diesel Sales",
                  amount: "₹85,000",
                  percentage: "+8%",
                  icon: Icons.local_gas_station,
                  color: Colors.purple,
                ),
                _buildRevenueCard(
                  title: "CNG Sales",
                  amount: "₹25,000",
                  percentage: "+22%",
                  icon: Icons.propane_tank,
                  color: Colors.blue,
                ),
                _buildRevenueCard(
                  title: "EV Charging",
                  amount: "₹15,000",
                  percentage: "+35%",
                  icon: Icons.ev_station,
                  color: greenColor,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              "Recent Transactions",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildTransactionList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRevenueCard() {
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
                  Icons.trending_up,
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
            "Total Revenue",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "₹2,45,000",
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
                      "18.5%",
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

  Widget _buildRevenueCard({
    required String title,
    required String amount,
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
            amount,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    final transactions = [
      {"type": "Petrol", "amount": "₹850", "time": "2 hours ago", "icon": Icons.local_gas_station, "color": Colors.orange},
      {"type": "Diesel", "amount": "₹1,200", "time": "3 hours ago", "icon": Icons.local_gas_station, "color": Colors.purple},
      {"type": "EV Charging", "amount": "₹350", "time": "5 hours ago", "icon": Icons.ev_station, "color": greenColor},
      {"type": "CNG", "amount": "₹500", "time": "6 hours ago", "icon": Icons.propane_tank, "color": Colors.blue},
    ];

    return Column(
      children: transactions.map((tx) {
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
              backgroundColor: (tx["color"] as Color).withOpacity(0.1),
              child: Icon(
                tx["icon"] as IconData,
                color: tx["color"] as Color,
                size: 20,
              ),
            ),
            title: Text(
              tx["type"] as String,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              tx["time"] as String,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            trailing: Text(
              tx["amount"] as String,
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

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/owner_colors.dart';

/// Admin reports page with analytics charts and statistics.
/// 
/// Design System: Uses centralized OwnerColors for consistency.
class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        title: const Text(
          "Reports & Analytics",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "User Growth",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.elementSpacing),
            _ChartCard(
              child: SizedBox(
                height: 250,
                child: LineChart(
                  _buildLineChartData(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Platform Statistics",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.elementSpacing),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: "Daily Active Users",
                    value: "842",
                    change: "+12%",
                    isPositive: true,
                    icon: Icons.people,
                    color: OwnerColors.customerBlue,
                  ),
                ),
                const SizedBox(width: OwnerColors.elementSpacing),
                Expanded(
                  child: _StatCard(
                    title: "New Registrations",
                    value: "45",
                    change: "+8%",
                    isPositive: true,
                    icon: Icons.person_add,
                    color: OwnerColors.successGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OwnerColors.elementSpacing),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: "Revenue Today",
                    value: "₹8.2K",
                    change: "+15%",
                    isPositive: true,
                    icon: Icons.attach_money,
                    color: OwnerColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: OwnerColors.elementSpacing),
                Expanded(
                  child: _StatCard(
                    title: "Pending Issues",
                    value: "3",
                    change: "-25%",
                    isPositive: true,
                    icon: Icons.error_outline,
                    color: OwnerColors.sosOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              "Revenue Distribution",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.elementSpacing),
            _ChartCard(
              child: SizedBox(
                height: 200,
                child: PieChart(
                  _buildPieChartData(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildLineChartData() {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: OwnerColors.borderLight,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                '${value.toInt()}',
                style: const TextStyle(
                  color: OwnerColors.textSecondary,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
              if (value.toInt() >= 0 && value.toInt() < months.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    months[value.toInt()],
                    style: const TextStyle(
                      color: OwnerColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 2),
            FlSpot(1, 4),
            FlSpot(2, 3),
            FlSpot(3, 6),
            FlSpot(4, 5),
            FlSpot(5, 7),
          ],
          isCurved: true,
          color: OwnerColors.primaryGreen,
          barWidth: 3,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: OwnerColors.primaryGreen.withOpacity(0.1),
          ),
        ),
      ],
      minX: 0,
      maxX: 5,
      minY: 0,
      maxY: 8,
    );
  }

  PieChartData _buildPieChartData() {
    return PieChartData(
      sectionsSpace: 2,
      centerSpaceRadius: 50,
      sections: [
        PieChartSectionData(
          value: 40,
          title: '40%',
          color: OwnerColors.primaryGreen,
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: OwnerColors.textWhite,
          ),
        ),
        PieChartSectionData(
          value: 30,
          title: '30%',
          color: OwnerColors.customerBlue,
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: OwnerColors.textWhite,
          ),
        ),
        PieChartSectionData(
          value: 20,
          title: '20%',
          color: OwnerColors.sosOrange,
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: OwnerColors.textWhite,
          ),
        ),
        PieChartSectionData(
          value: 10,
          title: '10%',
          color: OwnerColors.successGreen,
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: OwnerColors.textWhite,
          ),
        ),
      ],
    );
  }
}

/// Chart card wrapper widget
class _ChartCard extends StatelessWidget {
  final Widget child;

  const _ChartCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(OwnerColors.cardPadding),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: child,
    );
  }
}

/// Statistic card widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String change;
  final bool isPositive;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(OwnerColors.smallBorderRadius),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive
                      ? OwnerColors.successGreen.withOpacity(0.1)
                      : OwnerColors.errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(OwnerColors.smallBorderRadius),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPositive ? OwnerColors.successGreen : OwnerColors.errorRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: OwnerColors.elementSpacing),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: OwnerColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: OwnerColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

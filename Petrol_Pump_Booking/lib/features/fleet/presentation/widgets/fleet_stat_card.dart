import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Reusable stat card widget for Fleet Dashboard
/// 
/// Displays a metric with icon, value, and label
/// Consistent with the owner dashboard design system using centralized colors
class FleetStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final String value;
  final String label;

  const FleetStatCard({
    Key? key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = OwnerColors.textWhite,
    this.iconBackgroundColor = OwnerColors.primaryGreen,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      padding: const EdgeInsets.all(OwnerColors.cardPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: iconBackgroundColor,
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: OwnerColors.sectionSpacing),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: OwnerColors.textPrimary,
            ),
          ),
          const SizedBox(height: OwnerColors.smallSpacing),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: OwnerColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

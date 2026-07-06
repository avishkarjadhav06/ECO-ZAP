import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet Company Retail Page
/// Shows company and registration details
class FleetCompanyRetailPage extends StatelessWidget {
  const FleetCompanyRetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Company Retail"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(
              title: "Company Information",
              icon: Icons.business,
              iconColor: OwnerColors.customerBlue,
              items: [
                _buildInfoRow("Company Name", "ABC Transport Company"),
                _buildInfoRow("Registration Number", "REG-2024-ABC-001"),
                _buildInfoRow("Company Type", "Private Limited"),
                _buildInfoRow("Established", "2020"),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),
            _buildInfoCard(
              title: "Contact Details",
              icon: Icons.contact_phone,
              iconColor: OwnerColors.primaryGreen,
              items: [
                _buildInfoRow("Address", "123 Transport Avenue\nMumbai, Maharashtra\n400001"),
                _buildInfoRow("Phone", "+91 98765 43210"),
                _buildInfoRow("Email", "contact@abctransport.com"),
                _buildInfoRow("Website", "www.abctransport.com"),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),
            _buildInfoCard(
              title: "License & Registration",
              icon: Icons.verified,
              iconColor: OwnerColors.successGreen,
              items: [
                _buildInfoRow("Transport License", "TL-MH-2020-12345"),
                _buildInfoRow("GST Number", "27ABCDE1234F1Z5"),
                _buildInfoRow("PAN Number", "ABCDE1234F"),
                _buildInfoRow("Status", "Active"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(OwnerColors.cardPadding),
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
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: OwnerColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: OwnerColors.textSecondary,
              ),
            ),
          ),
          const Text(": ", style: TextStyle(color: OwnerColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: OwnerColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

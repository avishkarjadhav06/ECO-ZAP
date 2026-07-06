import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet Help & Support Page
/// Shows support contact information
class FleetHelpSupportPage extends StatelessWidget {
  const FleetHelpSupportPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Help & Support"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContactCard(
              title: "Customer Support",
              icon: Icons.headset_mic,
              iconColor: OwnerColors.customerBlue,
              items: [
                _buildContactItem(
                  "Support Phone",
                  "+91 1800-123-4567",
                  Icons.phone,
                  () => _makePhoneCall("+911800123456"),
                ),
                _buildContactItem(
                  "Support Email",
                  "support@petrelpump.com",
                  Icons.email,
                  () => _sendEmail("support@petrelpump.com"),
                ),
                _buildContactItem(
                  "Working Hours",
                  "Mon - Sat: 9:00 AM - 6:00 PM",
                  Icons.access_time,
                  null,
                ),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),
            _buildContactCard(
              title: "Emergency Support",
              icon: Icons.emergency,
              iconColor: OwnerColors.errorRed,
              items: [
                _buildContactItem(
                  "Emergency Helpline",
                  "1800-911-911 (24/7)",
                  Icons.phone,
                  () => _makePhoneCall("1800911911"),
                ),
                _buildContactItem(
                  "SOS Support",
                  "+91 98765 00000",
                  Icons.warning_amber_rounded,
                  () => _makePhoneCall("+919876500000"),
                ),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),
            _buildContactCard(
              title: "Office Address",
              icon: Icons.location_on,
              iconColor: OwnerColors.primaryGreen,
              items: [
                _buildContactItem(
                  "Head Office",
                  "Petrol Pump Booking Pvt Ltd\n456 Business Park\nMumbai, Maharashtra - 400001",
                  Icons.business,
                  null,
                ),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),
            _buildFAQSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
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

  Widget _buildContactItem(
    String label,
    String value,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: OwnerColors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: OwnerColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: onTap != null
                            ? OwnerColors.primaryGreen
                            : OwnerColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: OwnerColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQSection() {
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
                  color: OwnerColors.sosOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.help_outline,
                    color: OwnerColors.sosOrange, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                "Quick Help",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: OwnerColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "• For booking issues, contact support team\n"
            "• For payment queries, check wallet section\n"
            "• For SOS emergencies, use emergency helpline\n"
            "• For vehicle issues, contact vehicle management",
            style: TextStyle(
              fontSize: 14,
              color: OwnerColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }
}

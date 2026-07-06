import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet SOS Detail Page
/// Shows full details of an assigned SOS request
class FleetSOSDetailPage extends StatelessWidget {
  final Map<String, dynamic> sosData;
  final String sosId;

  const FleetSOSDetailPage({
    Key? key,
    required this.sosData,
    required this.sosId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("SOS Request Details"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info Card
            _buildInfoCard(
              context,
              title: "User Information",
              icon: Icons.person,
              iconColor: OwnerColors.customerBlue,
              children: [
                _buildInfoRow("Name", sosData['userName'] ?? 'N/A'),
                _buildInfoRow("Phone", sosData['userPhone'] ?? 'N/A',
                    isClickable: true,
                    onTap: () => _makePhoneCall(sosData['userPhone'])),
                _buildInfoRow("Status", sosData['status'] ?? 'N/A'),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),

            // Location Card
            _buildInfoCard(
              context,
              title: "Location Details",
              icon: Icons.location_on,
              iconColor: OwnerColors.errorRed,
              children: [
                _buildInfoRow("Address", sosData['address'] ?? 'N/A'),
                if (sosData['latitude'] != null && sosData['longitude'] != null)
                  _buildInfoRow("Coordinates",
                      "${sosData['latitude']}, ${sosData['longitude']}"),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openMaps(
                      sosData['latitude'],
                      sosData['longitude'],
                    ),
                    icon: const Icon(Icons.map),
                    label: const Text("Open in Google Maps"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OwnerColors.primaryGreen,
                      foregroundColor: OwnerColors.textWhite,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          OwnerColors.buttonBorderRadius,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),

            // Request Details Card
            _buildInfoCard(
              context,
              title: "Request Details",
              icon: Icons.info_outline,
              iconColor: OwnerColors.sosOrange,
              children: [
                _buildInfoRow("Fuel Type", sosData['fuelType'] ?? 'N/A'),
                _buildInfoRow("Urgency", sosData['urgency'] ?? 'N/A'),
                _buildInfoRow("Notes",
                    sosData['notes'] ?? 'No additional notes'),
                _buildInfoRow(
                    "Created At", _formatTimestamp(sosData['createdAt'])),
                if (sosData['approvedAt'] != null)
                  _buildInfoRow(
                      "Approved At", _formatTimestamp(sosData['approvedAt'])),
                if (sosData['updatedAt'] != null)
                  _buildInfoRow(
                      "Updated At", _formatTimestamp(sosData['updatedAt'])),
              ],
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),

            // Action Buttons
            if (sosData['status'] == 'approved' || sosData['status'] == 'in_progress')
              Column(
                children: [
                  if (sosData['status'] == 'approved')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _updateStatus(context, 'in_progress'),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("Mark as In Progress"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: OwnerColors.customerBlue,
                          foregroundColor: OwnerColors.textWhite,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              OwnerColors.buttonBorderRadius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (sosData['status'] == 'in_progress') ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _updateStatus(context, 'completed'),
                        icon: const Icon(Icons.check_circle),
                        label: const Text("Mark as Completed"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: OwnerColors.successGreen,
                          foregroundColor: OwnerColors.textWhite,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              OwnerColors.buttonBorderRadius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, String newStatus) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Update Firestore
      await FirebaseFirestore.instance
          .collection('sos_requests')
          .doc(sosId)
          .update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
        if (newStatus == 'completed') 'completedAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;
      
      // Close loading dialog
      Navigator.pop(context);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'in_progress'
                ? 'SOS marked as In Progress'
                : 'SOS marked as Completed',
          ),
          backgroundColor: OwnerColors.successGreen,
        ),
      );

      // Go back to dashboard
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      
      // Close loading dialog
      Navigator.pop(context);
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: ${e.toString()}'),
          backgroundColor: OwnerColors.errorRed,
        ),
      );
    }
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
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
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isClickable = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
            child: isClickable && onTap != null
                ? GestureDetector(
                    onTap: onTap,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: OwnerColors.primaryGreen,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                : Text(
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

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      final DateTime dt = (timestamp as Timestamp).toDate();
      return "${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute}";
    } catch (e) {
      return 'N/A';
    }
  }

  Future<void> _makePhoneCall(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) return;

    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _openMaps(double? latitude, double? longitude) async {
    if (latitude == null || longitude == null) return;

    // Use Google Maps navigation URL with driving mode
    final Uri mapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving',
    );

    if (await canLaunchUrl(mapsUri)) {
      await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    }
  }
}

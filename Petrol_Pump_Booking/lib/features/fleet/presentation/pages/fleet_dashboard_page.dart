import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:petrol_pump_booking/features/sos/services/sos_service.dart';
import '../../../../core/constants/owner_colors.dart';
import '../widgets/fleet_stat_card.dart';
import 'fleet_sos_detail_page.dart';
import 'fleet_notifications_page.dart';

/// Fleet Dashboard page displaying key metrics and statistics
///
/// Shows 4 stat cards:
/// - Total Vehicles
/// - Active Bookings
/// - Monthly Spend
/// - Fuel Saved
class FleetDashboardPage extends StatelessWidget {
  const FleetDashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Fleet Dashboard"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FleetNotificationsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              padding: const EdgeInsets.all(OwnerColors.cardPadding),
              decoration: BoxDecoration(
                color: OwnerColors.backgroundWhite,
                borderRadius:
                    BorderRadius.circular(OwnerColors.cardBorderRadius),
                boxShadow: OwnerColors.standardShadow,
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: OwnerColors.primaryGreen,
                    child: Icon(Icons.local_shipping,
                        size: 30, color: OwnerColors.textWhite),
                  ),
                  SizedBox(width: OwnerColors.sectionSpacing),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back!",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: OwnerColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "ABC Transport Company",
                          style: TextStyle(
                            fontSize: 14,
                            color: OwnerColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section Title
            const Text(
              "Fleet Overview",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),

            // Stat Cards Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: OwnerColors.sectionSpacing,
              mainAxisSpacing: OwnerColors.sectionSpacing,
              childAspectRatio: 1.0,
              children: const [
                FleetStatCard(
                  icon: Icons.local_shipping,
                  iconColor: OwnerColors.textWhite,
                  iconBackgroundColor: OwnerColors.customerBlue,
                  value: "25",
                  label: "Total Vehicles",
                ),
                FleetStatCard(
                  icon: Icons.book,
                  iconColor: OwnerColors.textWhite,
                  iconBackgroundColor: OwnerColors.primaryGreen,
                  value: "8",
                  label: "Active Bookings",
                ),
                FleetStatCard(
                  icon: Icons.currency_rupee,
                  iconColor: OwnerColors.textWhite,
                  iconBackgroundColor: OwnerColors.primaryGreen,
                  value: "₹1.2L",
                  label: "Monthly Spend",
                ),
                FleetStatCard(
                  icon: Icons.eco,
                  iconColor: OwnerColors.textWhite,
                  iconBackgroundColor: OwnerColors.sosOrange,
                  value: "15%",
                  label: "Fuel Saved",
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              "Assigned SOS Requests",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),
            StreamBuilder<QuerySnapshot>(
              stream: SosService().streamAssignedToFleet(
                  FirebaseAuth.instance.currentUser?.uid ?? ''),
              builder: (context, snap) {
                final currentFleetUid = FirebaseAuth.instance.currentUser?.uid ?? '';
                
                if (snap.connectionState == ConnectionState.waiting) {
                  print('==================================================');
                  print('⏳ FLEET DASHBOARD: Loading SOS Requests');
                  print('Fleet UID: $currentFleetUid');
                  print('==================================================');
                  return const Center(child: CircularProgressIndicator());
                }
                
                // Check for errors (like missing index)
                if (snap.hasError) {
                  print('==================================================');
                  print('❌ DASHBOARD ERROR: Fleet SOS Stream');
                  print('Fleet UID: $currentFleetUid');
                  print('Error: ${snap.error}');
                  print('Error Type: ${snap.error.runtimeType}');
                  if (snap.error is FirebaseException) {
                    final fbError = snap.error as FirebaseException;
                    print('Firebase Error Code: ${fbError.code}');
                    print('Firebase Error Message: ${fbError.message}');
                  }
                  print('==================================================');
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: OwnerColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                      boxShadow: OwnerColors.standardShadow,
                      border: Border.all(color: OwnerColors.errorRed, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: OwnerColors.errorRed,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Firestore Query Error',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: OwnerColors.errorRed,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Check console logs for details.\nYou may need to create a Firestore index.',
                          style: TextStyle(
                            fontSize: 14,
                            color: OwnerColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }
                
                final docs = snap.data?.docs ?? [];
                
                print('==================================================');
                print('📊 DASHBOARD: Fleet SOS Results');
                print('Current Fleet UID: $currentFleetUid');
                print('Documents found: ${docs.length}');
                print('--------------------------------------------------');
                if (docs.isNotEmpty) {
                  for (var doc in docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    print('  📄 SOS Document ${doc.id}:');
                    print('     User: ${data['userName']} (${data['userPhone']})');
                    print('     Status: ${data['status']}');
                    print('     FleetAssignedTo: ${data['fleetAssignedTo']}');
                    print('     ApprovedBy: ${data['approvedBy']}');
                    print('     Urgency: ${data['urgency']}');
                    print('     Match: ${data['fleetAssignedTo'] == currentFleetUid ? "✅ YES" : "❌ NO"}');
                    print('  --------------------------------------------------');
                  }
                } else {
                  print('  ℹ️  No documents returned from query');
                  print('  ℹ️  This could mean:');
                  print('     1. No SOS requests assigned to fleet UID: $currentFleetUid');
                  print('     2. All assigned requests are "completed" (query filters them out)');
                  print('     3. Check pump owner is assigning to correct fleet UID');
                }
                print('==================================================');
                
                if (docs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: OwnerColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                      boxShadow: OwnerColors.standardShadow,
                    ),
                    child: const Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 48,
                            color: OwnerColors.sosOrange,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No Assigned SOS Requests',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: OwnerColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildSOSCard(context, doc.id, data);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildSOSCard(BuildContext context, String sosId, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            // Open Google Maps navigation directly when tapping the card
            final double? latitude = data['latitude'];
            final double? longitude = data['longitude'];
            
            if (latitude != null && longitude != null) {
              final Uri googleMapsUrl = Uri.parse(
                "https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving"
              );
              
              try {
                if (await canLaunchUrl(googleMapsUrl)) {
                  await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Unable to open Google Maps'),
                        backgroundColor: OwnerColors.errorRed,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: OwnerColors.errorRed,
                    ),
                  );
                }
              }
            } else {
              // If no coordinates, open detail page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FleetSOSDetailPage(
                    sosId: sosId,
                    sosData: data,
                  ),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
          child: Padding(
            padding: const EdgeInsets.all(OwnerColors.cardPadding),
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
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: OwnerColors.sosOrange,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['userName'] ?? 'Unknown User',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: OwnerColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data['userPhone'] ?? 'No contact',
                            style: const TextStyle(
                              fontSize: 14,
                              color: OwnerColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(data['status']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        (data['status'] ?? 'pending').toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(data['status']),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_gas_station,
                            size: 16,
                            color: OwnerColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            data['fuelType'] ?? 'N/A',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: OwnerColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getUrgencyColor(data['urgency']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        data['urgency'] ?? 'N/A',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getUrgencyColor(data['urgency']),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: OwnerColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        data['address'] ?? 'No address provided',
                        style: const TextStyle(
                          fontSize: 14,
                          color: OwnerColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 16,
                      color: OwnerColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatTimestamp(data['createdAt']),
                      style: const TextStyle(
                        fontSize: 12,
                        color: OwnerColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: OwnerColors.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return OwnerColors.successGreen;
      case 'in_progress':
        return OwnerColors.customerBlue;
      case 'pending':
        return OwnerColors.sosOrange;
      case 'completed':
        return const Color(0xFF9C27B0); // Purple
      default:
        return OwnerColors.textSecondary;
    }
  }

  static Color _getUrgencyColor(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'critical':
        return OwnerColors.errorRed;
      case 'high':
        return OwnerColors.sosOrange;
      case 'medium':
        return const Color(0xFFFFA726); // Lighter orange
      case 'low':
        return OwnerColors.successGreen;
      default:
        return OwnerColors.textSecondary;
    }
  }

  static String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      final DateTime dt = (timestamp as Timestamp).toDate();
      return "${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return 'N/A';
    }
  }
}

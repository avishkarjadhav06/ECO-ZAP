import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/owner_colors.dart';
import '../../../auth/services/auth_service.dart';
import '../../../auth/presentation/pages/login_page.dart';
import 'fleet_notifications_page.dart';
import 'fleet_company_retail_page.dart';
import 'fleet_vehicle_management_page.dart';
import 'fleet_help_support_page.dart';
import 'fleet_wallet_page.dart';
import '../../../owner/presentation/pages/station_details_page.dart';

/// Fleet Profile page for managing fleet owner settings and information
/// 
/// Features:
/// - Profile header with company info
/// - Menu options (Company Details, Vehicle Management, etc.)
/// - Logout functionality
class FleetProfilePage extends StatelessWidget {
  FleetProfilePage({Key? key}) : super(key: key);

  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // TEMPORARY: Create test station for development
  Future<void> _createTestStation(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Creating test station...')),
      );

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('No user logged in');
      }

      // Create station document
      final stationRef = await _firestore.collection('fuel_stations').add({
        'name': 'ABC Fleet Fuel Station',
        'address': '456 Transport Road, Mumbai, Maharashtra, 400001',
        'phone': '+91 9876543210',
        'email': 'station@abcfleet.com',
        'type': 'petrol',
        'latitude': 19.0760,
        'longitude': 72.8777,
        'services': [
          {'type': 'petrol', 'name': 'Petrol', 'price': '95.50'},
          {'type': 'diesel', 'name': 'Diesel', 'price': '88.20'},
          {'type': 'cng', 'name': 'CNG', 'price': '65.30'},
        ],
        'operatingHours': {
          'weekdays': 'Monday - Friday',
          'weekdaysTiming': '6:00 AM - 10:00 PM',
          'weekends': 'Saturday - Sunday',
          'weekendsTiming': '7:00 AM - 9:00 PM',
        },
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      final stationId = stationRef.id;
      print('✅ Created station: $stationId');

      // Link to current Fleet Owner
      await _firestore.collection('users').doc(currentUser.uid).update({
        'stationId': stationId,
      });

      print('✅ Linked station to Fleet Owner: ${currentUser.uid}');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Test station created!\nID: $stationId'),
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Error creating test station: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Close dialog
              
              try {
                // Call logout service
                await _authService.logout();
                
                // Navigate to login page and clear all routes
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginPage(),
                    ),
                    (route) => false, // Remove all previous routes
                  );
                }
              } catch (e) {
                // Show error if logout fails
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Logout failed: ${e.toString()}'),
                      backgroundColor: OwnerColors.errorRed,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: OwnerColors.errorRed,
              foregroundColor: OwnerColors.textWhite,
            ),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
    Color? backgroundColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: OwnerColors.elementSpacing),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? OwnerColors.backgroundWhite,
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
          boxShadow: OwnerColors.standardShadow,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: OwnerColors.cardPadding,
            vertical: OwnerColors.smallSpacing,
          ),
          leading: CircleAvatar(
            backgroundColor: (iconColor ?? OwnerColors.primaryGreen)
                .withOpacity(0.1),
            child: Icon(
              icon,
              color: iconColor ?? OwnerColors.primaryGreen,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: iconColor == OwnerColors.sosOrange ? OwnerColors.sosOrange : OwnerColors.textPrimary,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 18,
            color: iconColor == OwnerColors.sosOrange ? OwnerColors.sosOrange : OwnerColors.textSecondary,
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Fleet Profile"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.sectionSpacing),
        child: Column(
          children: [
            // Profile Header with Firebase Data
            FutureBuilder<Map<String, dynamic>>(
              future: _authService.getUserProfile(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: OwnerColors.lightGreen,
                      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                      boxShadow: OwnerColors.standardShadow,
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: OwnerColors.primaryGreen,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: OwnerColors.lightGreen,
                      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                      boxShadow: OwnerColors.standardShadow,
                    ),
                    child: const Center(
                      child: Text(
                        "Profile not found",
                        style: TextStyle(
                          fontSize: 16,
                          color: OwnerColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }

                final userData = snapshot.data!;
                final fullName = userData['fullName'] ?? 'Fleet Owner';
                final companyName = userData['companyName'] ?? 'Transport Company';
                final email = userData['email'] ?? '';
                final phone = userData['phone'] ?? '';
                final fleetLicense = userData['fleetLicense'] ?? '';

                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: OwnerColors.lightGreen,
                    borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                    boxShadow: OwnerColors.standardShadow,
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundColor: OwnerColors.primaryGreen,
                        child: Icon(
                          Icons.local_shipping,
                          size: 50,
                          color: OwnerColors.textWhite,
                        ),
                      ),
                      const SizedBox(height: OwnerColors.sectionSpacing),
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: OwnerColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: OwnerColors.smallSpacing),
                      Text(
                        companyName,
                        style: const TextStyle(
                          fontSize: 16,
                          color: OwnerColors.textSecondary,
                        ),
                      ),
                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: OwnerColors.textSecondary,
                          ),
                        ),
                      ],
                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          phone,
                          style: const TextStyle(
                            fontSize: 14,
                            color: OwnerColors.textSecondary,
                          ),
                        ),
                      ],
                      if (fleetLicense.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          margin: const EdgeInsets.only(top: OwnerColors.smallSpacing),
                          padding: const EdgeInsets.symmetric(
                            horizontal: OwnerColors.sectionSpacing,
                            vertical: OwnerColors.smallSpacing,
                          ),
                          decoration: BoxDecoration(
                            color: OwnerColors.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.badge,
                                size: 18,
                                color: OwnerColors.primaryGreen,
                              ),
                              const SizedBox(width: OwnerColors.smallSpacing),
                              Text(
                                "License: $fleetLicense",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: OwnerColors.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            
            // Menu Section
            _buildMenuCard(
              title: "Notifications",
              icon: Icons.notifications,
              iconColor: OwnerColors.customerBlue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FleetNotificationsPage(),
                  ),
                );
              },
            ),
            _buildMenuCard(
              title: "Company Retail",
              icon: Icons.business,
              iconColor: OwnerColors.primaryGreen,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FleetCompanyRetailPage(),
                  ),
                );
              },
            ),
            _buildMenuCard(
              title: "Station Details",
              icon: Icons.local_gas_station,
              iconColor: OwnerColors.customerBlue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StationDetailsPage(),
                  ),
                );
              },
            ),
            _buildMenuCard(
              title: "Vehicle Management",
              icon: Icons.local_shipping,
              iconColor: OwnerColors.customerBlue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FleetVehicleManagementPage(),
                  ),
                );
              },
            ),
            _buildMenuCard(
              title: "Wallet & Payments",
              icon: Icons.account_balance_wallet,
              iconColor: OwnerColors.successGreen,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FleetWalletPage(),
                  ),
                );
              },
            ),
            _buildMenuCard(
              title: "Help & Support",
              icon: Icons.help_outline,
              iconColor: OwnerColors.primaryGreen,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FleetHelpSupportPage(),
                  ),
                );
              },
            ),
            // TEMPORARY: Button to create test station and link it
            _buildMenuCard(
              title: "🔧 DEV: Create Test Station",
              icon: Icons.engineering,
              iconColor: Colors.purple,
              backgroundColor: Colors.purple.shade50,
              onTap: () => _createTestStation(context),
            ),
            const SizedBox(height: OwnerColors.smallSpacing),
            _buildMenuCard(
              title: "Logout",
              icon: Icons.logout,
              iconColor: OwnerColors.sosOrange,
              onTap: () => _handleLogout(context),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';
import '../../../auth/services/auth_service.dart';
import '../../../auth/presentation/pages/login_page.dart';
import 'admin_fuel_news_page.dart';
import 'admin_send_notification_page.dart';
import 'admin_notification_history_page.dart';

/// Admin profile page with settings and actions.
/// 
/// Design System: Uses centralized OwnerColors for consistency.
class AdminProfilePage extends StatelessWidget {
  AdminProfilePage({super.key});

  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        title: const Text(
          "Admin Profile",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card with Firebase Data
            FutureBuilder<Map<String, dynamic>>(
              future: _authService.getUserProfile(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(40),
                    decoration: const BoxDecoration(
                      color: OwnerColors.lightGreen,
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
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: OwnerColors.lightGreen,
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
                final fullName = userData['fullName'] ?? 'Admin User';
                final email = userData['email'] ?? 'admin@petrolbooking.com';
                final phone = userData['phone'] ?? '';
                final role = userData['role'] ?? 'admin';

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: OwnerColors.lightGreen,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: OwnerColors.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings,
                          color: OwnerColors.textWhite,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: OwnerColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: OwnerColors.textSecondary,
                        ),
                      ),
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
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: OwnerColors.primaryGreen,
                          borderRadius: BorderRadius.circular(OwnerColors.smallBorderRadius),
                        ),
                        child: Text(
                          role == 'admin' ? 'Administrator' : role.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: OwnerColors.textWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            
            // Menu Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OwnerColors.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Management",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: OwnerColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: OwnerColors.elementSpacing),
                  _MenuCard(
                    icon: Icons.newspaper,
                    title: "Fuel News",
                    subtitle: "Manage fuel news and updates",
                    color: OwnerColors.customerBlue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminFuelNewsPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: OwnerColors.elementSpacing),
                  _MenuCard(
                    icon: Icons.notifications_active,
                    title: "Send Notifications",
                    subtitle: "Broadcast messages to users",
                    color: OwnerColors.sosOrange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminSendNotificationPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: OwnerColors.elementSpacing),
                  _MenuCard(
                    icon: Icons.history,
                    title: "Notification History",
                    subtitle: "View all sent notifications",
                    color: OwnerColors.customerBlue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminNotificationHistoryPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Account",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: OwnerColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: OwnerColors.elementSpacing),
                  _MenuCard(
                    icon: Icons.settings,
                    title: "Settings",
                    subtitle: "App preferences and configuration",
                    color: OwnerColors.iconSecondary,
                    onTap: () {
                      // TODO: Navigate to settings
                    },
                  ),
                  const SizedBox(height: OwnerColors.elementSpacing),
                  _MenuCard(
                    icon: Icons.help_outline,
                    title: "Help & Support",
                    subtitle: "Get help and contact support",
                    color: OwnerColors.primaryGreen,
                    onTap: () {
                      // TODO: Navigate to help
                    },
                  ),
                  const SizedBox(height: OwnerColors.elementSpacing),
                  _MenuCard(
                    icon: Icons.logout,
                    title: "Logout",
                    subtitle: "Sign out from admin panel",
                    color: OwnerColors.errorRed,
                    onTap: () {
                      _showLogoutDialog(context);
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        ),
        title: const Text(
          "Logout",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: OwnerColors.textPrimary,
          ),
        ),
        content: const Text(
          "Are you sure you want to logout?",
          style: TextStyle(
            color: OwnerColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              "Cancel",
              style: TextStyle(color: OwnerColors.textSecondary),
            ),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
              ),
            ),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }
}

/// Menu card widget
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: OwnerColors.backgroundWhite,
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
          boxShadow: OwnerColors.standardShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: OwnerColors.elementSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: OwnerColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: OwnerColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: OwnerColors.iconSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

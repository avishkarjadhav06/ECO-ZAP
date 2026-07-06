import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/owner_colors.dart';
import '../../services/admin_service.dart';
import '../../../sos/services/sos_service.dart';
import 'admin_approvals_page.dart';
import 'admin_reports_page.dart';
import 'admin_owner_list_page.dart';
import 'admin_sos_list_page.dart';
import 'admin_edit_requests_page.dart';

/// Admin dashboard showing platform overview with realtime statistics.
///
/// Design System: Uses centralized OwnerColors for consistency with Owner module.
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final adminService = AdminService();
    final sosService = SosService();

    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(OwnerColors.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Platform Overview",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: OwnerColors.textPrimary,
                ),
              ),
              const SizedBox(height: OwnerColors.sectionSpacing),
              
              // Total Users (role == 'user')
              StreamBuilder<int>(
                stream: adminService.streamTotalUsersCount(),
                builder: (context, snapshot) {
                  final count = snapshot.hasData ? snapshot.data.toString() : '...';
                  return _DashboardCard(
                    title: "Total Users",
                    value: count,
                    icon: Icons.people,
                    gradient: const LinearGradient(
                      colors: [
                        OwnerColors.gradientGreenStart,
                        OwnerColors.gradientGreenEnd
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: OwnerColors.sectionSpacing),
              
              // Approved Pump Owners & Fleet Owners
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: adminService.streamApprovedPumpOwnersCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data.toString() : '...';
                        return _DashboardCard(
                          title: "Approved Pump Owners",
                          value: count,
                          icon: Icons.local_gas_station,
                          gradient: const LinearGradient(
                            colors: [OwnerColors.customerBlue, Color(0xFF64B5F6)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminOwnerListPage(
                                  status: 'approved',
                                  title: 'Approved Pump Owners',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: OwnerColors.sectionSpacing),
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: adminService.streamApprovedFleetOwnersCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data.toString() : '...';
                        return _DashboardCard(
                          title: "Approved Fleet Owners",
                          value: count,
                          icon: Icons.fire_truck,
                          gradient: const LinearGradient(
                            colors: [OwnerColors.primaryGreen, Color(0xFF66BB6A)],
                          ),
                          isSmall: true,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Fleet Owners list coming soon')),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OwnerColors.sectionSpacing),
              
              // Pending Approvals & Rejected Owners
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: adminService.streamPendingApprovalsCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data.toString() : '...';
                        return _DashboardCard(
                          title: "Pending Approvals",
                          value: count,
                          icon: Icons.approval,
                          gradient: const LinearGradient(
                            colors: [OwnerColors.sosOrange, Color(0xFFFF8A65)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminOwnerListPage(
                                  status: 'pending',
                                  title: 'Pending Approvals',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: OwnerColors.sectionSpacing),
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: adminService.streamRejectedOwnersCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data.toString() : '...';
                        return _DashboardCard(
                          title: "Rejected Owners",
                          value: count,
                          icon: Icons.block,
                          gradient: const LinearGradient(
                            colors: [OwnerColors.errorRed, Color(0xFFEF5350)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminOwnerListPage(
                                  status: 'rejected',
                                  title: 'Rejected Owners',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OwnerColors.sectionSpacing),
              
              // Total SOS & Pending SOS
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: adminService.streamTotalSOSCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data.toString() : '...';
                        return _DashboardCard(
                          title: "Total SOS",
                          value: count,
                          icon: Icons.emergency,
                          gradient: const LinearGradient(
                            colors: [OwnerColors.customerBlue, Color(0xFF42A5F5)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminSOSListPage(
                                  statusFilter: null,
                                  title: 'All SOS Requests',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: OwnerColors.sectionSpacing),
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: adminService.streamPendingSOSCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data.toString() : '...';
                        return _DashboardCard(
                          title: "Pending SOS",
                          value: count,
                          icon: Icons.warning_amber_rounded,
                          gradient: const LinearGradient(
                            colors: [OwnerColors.sosOrange, Color(0xFFFFB74D)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminSOSListPage(
                                  statusFilter: 'pending',
                                  title: 'Pending SOS Requests',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OwnerColors.sectionSpacing),
              
              // Failed Owners & Station Edit Requests
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .where('role', isEqualTo: 'pump_owner')
                          .where('status', isEqualTo: 'failed')
                          .snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length.toString() : '...';
                        return _DashboardCard(
                          title: "Failed Owners",
                          value: count,
                          icon: Icons.error_outline,
                          gradient: const LinearGradient(
                            colors: [Colors.red, Color(0xFFE57373)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminOwnerListPage(
                                  status: 'failed',
                                  title: 'Failed Registrations',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: OwnerColors.sectionSpacing),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('station_edit_requests')
                          .snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length.toString() : '...';
                        return _DashboardCard(
                          title: "Station Edit Requests",
                          value: count,
                          icon: Icons.edit_note,
                          gradient: const LinearGradient(
                            colors: [Colors.purple, Color(0xFFBA68C8)],
                          ),
                          isSmall: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminEditRequestsPage(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Quick Actions
              const Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: OwnerColors.textPrimary,
                ),
              ),
              const SizedBox(height: OwnerColors.sectionSpacing),
              StreamBuilder<int>(
                stream: adminService.streamPendingApprovalsCount(),
                builder: (context, snapshot) {
                  final count = snapshot.hasData ? snapshot.data! : 0;
                  return _QuickActionCard(
                    title: "Review Pending Approvals",
                    subtitle: "$count ${count == 1 ? 'owner' : 'owners'} awaiting verification",
                    icon: Icons.pending_actions,
                    color: OwnerColors.sosOrange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminApprovalsPage(),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: OwnerColors.elementSpacing),
              _QuickActionCard(
                title: "View Analytics",
                subtitle: "Check platform performance",
                icon: Icons.analytics,
                color: OwnerColors.customerBlue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminReportsPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dashboard card widget with gradient background
class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Gradient gradient;
  final bool isSmall;
  final VoidCallback? onTap;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    this.isSmall = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
      child: Container(
        padding: EdgeInsets.all(isSmall ? 16 : OwnerColors.cardPadding),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
          boxShadow: OwnerColors.standardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: OwnerColors.textWhite,
                      fontSize: isSmall ? 13 : 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  icon,
                  color: OwnerColors.textWhite.withOpacity(0.8),
                  size: isSmall ? 24 : 32,
                ),
              ],
            ),
            SizedBox(height: isSmall ? 8 : 12),
            Text(
              value,
              style: TextStyle(
                color: OwnerColors.textWhite,
                fontSize: isSmall ? 20 : 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick action card widget
class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
      child: Container(
        decoration: BoxDecoration(
          color: OwnerColors.backgroundWhite,
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
          boxShadow: OwnerColors.standardShadow,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: OwnerColors.textPrimary,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: OwnerColors.textSecondary,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: OwnerColors.iconSecondary,
          ),
        ),
      ),
    );
  }
}

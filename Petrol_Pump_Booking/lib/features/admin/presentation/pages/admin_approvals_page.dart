import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/owner_colors.dart';
import '../../services/admin_service.dart';

/// Admin approvals page for reviewing pending pump_owner and fleet_owner registrations.
///
/// Design System: Uses centralized OwnerColors for consistency.
class AdminApprovalsPage extends StatefulWidget {
  const AdminApprovalsPage({super.key});

  @override
  State<AdminApprovalsPage> createState() => _AdminApprovalsPageState();
}

class _AdminApprovalsPageState extends State<AdminApprovalsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        title: const Text(
          "Pending Approvals",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: OwnerColors.primaryGreen,
          unselectedLabelColor: OwnerColors.textSecondary,
          indicatorColor: OwnerColors.primaryGreen,
          tabs: const [
            Tab(text: 'User Approvals'),
            Tab(text: 'Station Edits'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserApprovalsTab(),
          _buildStationEditsTab(),
        ],
      ),
    );
  }

  Widget _buildUserApprovalsTab() {
    final adminService = AdminService();

    return StreamBuilder<QuerySnapshot>(
      stream: adminService.streamPendingApprovals(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final approvals = snapshot.data?.docs ?? [];

        // Filter only pump_owner and fleet_owner
        final filteredApprovals = approvals.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final role = data['role'] ?? '';
          return role == 'pump_owner' || role == 'fleet_owner';
        }).toList();

        if (filteredApprovals.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(OwnerColors.pagePadding),
          itemCount: filteredApprovals.length,
          itemBuilder: (context, index) {
            final doc = filteredApprovals[index];
            final approval = doc.data() as Map<String, dynamic>;
            final userId = doc.id;

            return Padding(
              padding:
                  const EdgeInsets.only(bottom: OwnerColors.sectionSpacing),
              child: _ApprovalCard(
                userId: userId,
                name: approval['name'] ?? approval['fullName'] ?? 'Unknown',
                email: approval['email'] ?? '',
                phone: approval['phone'] ?? '',
                role: approval['role'] ?? '',
                createdAt: approval['createdAt'] as Timestamp?,
                onApprove: () async {
                  await _showApprovalDialog(
                    context,
                    approval['name'] ?? approval['fullName'] ?? 'User',
                    true,
                    userId,
                    adminService,
                  );
                },
                onReject: () async {
                  await _showApprovalDialog(
                    context,
                    approval['name'] ?? approval['fullName'] ?? 'User',
                    false,
                    userId,
                    adminService,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStationEditsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('station_edit_requests')
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final requests = snapshot.data?.docs ?? [];

        if (requests.isEmpty) {
          return _buildEmptyState(isStationEdits: true);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(OwnerColors.pagePadding),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final doc = requests[index];
            final request = doc.data() as Map<String, dynamic>;
            final requestId = doc.id;

            return Padding(
              padding:
                  const EdgeInsets.only(bottom: OwnerColors.sectionSpacing),
              child: _StationEditRequestCard(
                requestId: requestId,
                ownerId: request['ownerId'] ?? '',
                ownerName: request['ownerName'] ?? 'Unknown',
                currentData:
                    request['currentData'] as Map<String, dynamic>? ?? {},
                requestedData:
                    request['requestedData'] as Map<String, dynamic>? ?? {},
                createdAt: request['createdAt'] as Timestamp?,
                onApprove: () =>
                    _handleStationEditApproval(requestId, request, true),
                onReject: () =>
                    _handleStationEditApproval(requestId, request, false),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleStationEditApproval(
      String requestId, Map<String, dynamic> request, bool approve) async {
    try {
      print(
          '================ STATION EDIT ${approve ? 'APPROVAL' : 'REJECTION'} ================');
      print('Request ID: $requestId');
      print('Owner ID: ${request['ownerId']}');

      if (approve) {
        // Update users document with requested data
        final requestedData = request['requestedData'] as Map<String, dynamic>;

        await FirebaseFirestore.instance
            .collection('users')
            .doc(request['ownerId'])
            .update({
          ...requestedData,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        print('✅ User station data updated successfully');
      }

      // Update request status
      await FirebaseFirestore.instance
          .collection('station_edit_requests')
          .doc(requestId)
          .update({
        'status': approve ? 'approved' : 'rejected',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      print(
          '✅ Request status updated to: ${approve ? 'approved' : 'rejected'}');
      print('=============================================================');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approve
                ? 'Station update approved!'
                : 'Station update rejected'),
            backgroundColor: approve ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('================ STATION EDIT APPROVAL ERROR ================');
      print(e.toString());
      print('=============================================================');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildEmptyState({bool isStationEdits = false}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: OwnerColors.successGreen.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            isStationEdits
                ? "No Pending Station Edits"
                : "No Pending Approvals",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: OwnerColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isStationEdits
                ? "All station updates have been reviewed"
                : "All registrations have been reviewed",
            style: const TextStyle(
              fontSize: 14,
              color: OwnerColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showApprovalDialog(
    BuildContext context,
    String name,
    bool isApprove,
    String userId,
    AdminService adminService,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        ),
        title: Text(
          isApprove ? "Approve Registration" : "Reject Registration",
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: OwnerColors.textPrimary,
          ),
        ),
        content: Text(
          isApprove
              ? "Are you sure you want to approve $name?"
              : "Are you sure you want to reject $name?",
          style: const TextStyle(
            color: OwnerColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: OwnerColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isApprove ? OwnerColors.successGreen : OwnerColors.errorRed,
              foregroundColor: OwnerColors.textWhite,
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(OwnerColors.buttonBorderRadius),
              ),
            ),
            child: Text(isApprove ? "Approve" : "Reject"),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      final navigatorState = Navigator.of(context);
      bool loadingDialogShown = false;

      try {
        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (loadingContext) => PopScope(
            canPop: false,
            child: const Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(OwnerColors.primaryGreen),
              ),
            ),
          ),
        );
        loadingDialogShown = true;

        // Perform approval/rejection
        if (isApprove) {
          await adminService.approveUser(userId);
        } else {
          await adminService.rejectUser(userId);
        }

        // Close loading dialog
        if (loadingDialogShown) {
          navigatorState.pop();
          loadingDialogShown = false;
        }

        // Show success message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isApprove
                    ? '$name has been approved successfully'
                    : '$name has been rejected',
              ),
              backgroundColor:
                  isApprove ? OwnerColors.successGreen : OwnerColors.errorRed,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } catch (e) {
        print('==================================================');
        print('❌ ADMIN APPROVAL ERROR');
        print('Action: ${isApprove ? "Approve" : "Reject"}');
        print('User: $name');
        print('Error: ${e.toString()}');
        print('==================================================');

        // Close loading dialog if shown
        if (loadingDialogShown) {
          try {
            navigatorState.pop();
            loadingDialogShown = false;
          } catch (popError) {
            // Silently handle pop error
          }
        }

        // Show error message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: OwnerColors.errorRed,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }
}

/// Approval card widget
class _ApprovalCard extends StatelessWidget {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String role;
  final Timestamp? createdAt;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ApprovalCard({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.createdAt,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final roleDisplayName = role == 'pump_owner' ? 'Pump Owner' : 'Fleet Owner';
    final roleIcon =
        role == 'pump_owner' ? Icons.local_gas_station : Icons.fire_truck;
    final dateStr = createdAt != null
        ? DateFormat('MMM dd, yyyy').format(createdAt!.toDate())
        : 'N/A';

    return Container(
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(OwnerColors.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: OwnerColors.lightGreen,
                        borderRadius: BorderRadius.circular(
                            OwnerColors.buttonBorderRadius),
                      ),
                      child: Icon(
                        roleIcon,
                        color: OwnerColors.primaryGreen,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: OwnerColors.elementSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: OwnerColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.email,
                                size: 14,
                                color: OwnerColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  email,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: OwnerColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: OwnerColors.sosOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                            OwnerColors.smallBorderRadius),
                      ),
                      child: const Text(
                        "Pending",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: OwnerColors.sosOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OwnerColors.elementSpacing),
                Row(
                  children: [
                    _InfoChip(icon: Icons.phone, label: phone),
                    const SizedBox(width: OwnerColors.smallSpacing),
                    _InfoChip(icon: Icons.badge, label: roleDisplayName),
                    const SizedBox(width: OwnerColors.smallSpacing),
                    _InfoChip(icon: Icons.access_time, label: dateStr),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: OwnerColors.borderLight),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: OwnerColors.errorRed,
                      side: const BorderSide(color: OwnerColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            OwnerColors.buttonBorderRadius),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      "Reject",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: OwnerColors.elementSpacing),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OwnerColors.successGreen,
                      foregroundColor: OwnerColors.textWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            OwnerColors.buttonBorderRadius),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Approve",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small info chip widget
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: OwnerColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: OwnerColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Station Edit Request Card widget
class _StationEditRequestCard extends StatelessWidget {
  final String requestId;
  final String ownerId;
  final String ownerName;
  final Map<String, dynamic> currentData;
  final Map<String, dynamic> requestedData;
  final Timestamp? createdAt;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _StationEditRequestCard({
    required this.requestId,
    required this.ownerId,
    required this.ownerName,
    required this.currentData,
    required this.requestedData,
    required this.createdAt,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = createdAt != null
        ? DateFormat('MMM dd, yyyy • hh:mm a').format(createdAt!.toDate())
        : 'Unknown date';

    return Container(
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: OwnerColors.primaryGreen,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.edit_note, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ownerName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Changes comparison
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Requested Changes:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: OwnerColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...requestedData.keys.map((key) {
                  final oldValue = currentData[key] ?? '';
                  final newValue = requestedData[key] ?? '';

                  // Only show if changed
                  if (oldValue.toString() == newValue.toString()) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ChangeComparisonRow(
                      fieldName: _formatFieldName(key),
                      oldValue: oldValue.toString(),
                      newValue: newValue.toString(),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: OwnerColors.sosOrange,
                      side: const BorderSide(color: OwnerColors.sosOrange),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OwnerColors.successGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatFieldName(String key) {
    // Convert camelCase to Title Case with spaces
    final result = key.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(0)}',
    );
    return result[0].toUpperCase() + result.substring(1);
  }
}

/// Change comparison row widget
class _ChangeComparisonRow extends StatelessWidget {
  final String fieldName;
  final String oldValue;
  final String newValue;

  const _ChangeComparisonRow({
    required this.fieldName,
    required this.oldValue,
    required this.newValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fieldName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: OwnerColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current:',
                      style: TextStyle(
                        fontSize: 11,
                        color: OwnerColors.textSecondary.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      oldValue.isEmpty ? '(empty)' : oldValue,
                      style: TextStyle(
                        fontSize: 12,
                        color: oldValue.isEmpty
                            ? OwnerColors.textSecondary
                            : Colors.red.shade700,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward,
                  size: 16, color: OwnerColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New:',
                      style: TextStyle(
                        fontSize: 11,
                        color: OwnerColors.textSecondary.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      newValue.isEmpty ? '(empty)' : newValue,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: newValue.isEmpty
                            ? OwnerColors.textSecondary
                            : OwnerColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

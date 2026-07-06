import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/owner_colors.dart';
import '../../services/admin_service.dart';

/// Admin page to view filtered list of pump owners by status
class AdminOwnerListPage extends StatelessWidget {
  final String status; // 'approved', 'pending', 'rejected', 'failed'
  final String title;

  const AdminOwnerListPage({
    super.key,
    required this.status,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        title: Text(
          title,
          style: const TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: OwnerColors.textPrimary),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'pump_owner')
            .where('status', isEqualTo: status)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          print('================ ADMIN OWNER LIST ================');
          print('Status Filter: $status');
          print('Connection: ${snapshot.connectionState}');
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print('❌ Error: ${snapshot.error}');
            print('==================================================');
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final owners = snapshot.data?.docs ?? [];
          print('✅ Found ${owners.length} owners');
          print('==================================================');

          if (owners.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              // Count header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: OwnerColors.backgroundWhite,
                child: Text(
                  '${owners.length} ${_getStatusLabel()}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: OwnerColors.textPrimary,
                  ),
                ),
              ),
              // List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: owners.length,
                  itemBuilder: (context, index) {
                    final doc = owners[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final ownerId = doc.id;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _OwnerCard(
                        ownerId: ownerId,
                        data: data,
                        status: status,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getStatusLabel() {
    switch (status) {
      case 'approved':
        return 'Approved Owners';
      case 'pending':
        return 'Pending Approvals';
      case 'rejected':
        return 'Rejected Owners';
      case 'failed':
        return 'Failed Registrations';
      default:
        return 'Owners';
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No ${_getStatusLabel()}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: OwnerColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Owner card widget with approve/reject buttons for pending status
class _OwnerCard extends StatelessWidget {
  final String ownerId;
  final Map<String, dynamic> data;
  final String status;

  const _OwnerCard({
    required this.ownerId,
    required this.data,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final adminService = AdminService();
    final createdAt = data['createdAt'] as Timestamp?;
    final dateStr = createdAt != null
        ? DateFormat('MMM dd, yyyy').format(createdAt.toDate())
        : 'Unknown';

    return Container(
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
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
          // Header with status badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getStatusColor().withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.person, color: _getStatusColor(), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['fullName'] ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: OwnerColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: OwnerColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: status),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(
                  icon: Icons.local_gas_station,
                  label: 'Station',
                  value: data['stationName'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: data['email'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: data['phone'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: data['address'] ?? data['stationAddress'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.badge_outlined,
                  label: 'License',
                  value: data['licenseNumber'] ?? 'N/A',
                ),
              ],
            ),
          ),

          // Action buttons for pending status
          if (status == 'pending')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _handleReject(context, adminService),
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
                      onPressed: () => _handleApprove(context, adminService),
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

  Color _getStatusColor() {
    switch (status) {
      case 'approved':
        return OwnerColors.successGreen;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return OwnerColors.sosOrange;
      case 'failed':
        return Colors.red;
      default:
        return OwnerColors.textSecondary;
    }
  }

  Future<void> _handleApprove(BuildContext context, AdminService adminService) async {
    try {
      print('================ APPROVING OWNER ================');
      print('Owner ID: $ownerId');
      
      await adminService.approveUser(ownerId);
      
      print('✅ Owner approved successfully');
      print('=================================================');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Owner approved successfully'),
            backgroundColor: OwnerColors.successGreen,
          ),
        );
      }
    } catch (e) {
      print('================ APPROVAL ERROR ================');
      print(e.toString());
      print('================================================');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleReject(BuildContext context, AdminService adminService) async {
    try {
      print('================ REJECTING OWNER ================');
      print('Owner ID: $ownerId');
      
      await adminService.rejectUser(ownerId);
      
      print('✅ Owner rejected successfully');
      print('=================================================');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Owner rejected'),
            backgroundColor: OwnerColors.sosOrange,
          ),
        );
      }
    } catch (e) {
      print('================ REJECTION ERROR ================');
      print(e.toString());
      print('=================================================');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// Status badge widget
class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getColor(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Color _getColor() {
    switch (status) {
      case 'approved':
        return OwnerColors.successGreen;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return OwnerColors.sosOrange;
      case 'failed':
        return Colors.red;
      default:
        return OwnerColors.textSecondary;
    }
  }
}

/// Detail row widget
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: OwnerColors.textSecondary),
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
                style: const TextStyle(
                  fontSize: 14,
                  color: OwnerColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/owner_colors.dart';

/// Admin page to view and manage station edit requests with 3 tabs
class AdminEditRequestsPage extends StatefulWidget {
  const AdminEditRequestsPage({super.key});

  @override
  State<AdminEditRequestsPage> createState() => _AdminEditRequestsPageState();
}

class _AdminEditRequestsPageState extends State<AdminEditRequestsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
          "Station Edit Requests",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: OwnerColors.textPrimary),
        bottom: TabBar(
          controller: _tabController,
          labelColor: OwnerColors.primaryGreen,
          unselectedLabelColor: OwnerColors.textSecondary,
          indicatorColor: OwnerColors.primaryGreen,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRequestList('pending'),
          _buildRequestList('approved'),
          _buildRequestList('rejected'),
        ],
      ),
    );
  }

  Widget _buildRequestList(String status) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('station_edit_requests')
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        print('================ ADMIN EDIT REQUESTS ================');
        print('Status: $status');
        print('Connection: ${snapshot.connectionState}');
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ Error: ${snapshot.error}');
          print('====================================================');
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final requests = snapshot.data?.docs ?? [];
        print('✅ Found ${requests.length} $status requests');
        print('====================================================');

        if (requests.isEmpty) {
          return _buildEmptyState(status);
        }

        return Column(
          children: [
            // Count header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: OwnerColors.backgroundWhite,
              child: Text(
                '${requests.length} ${status.toUpperCase()} Requests',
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
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final doc = requests[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final requestId = doc.id;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _EditRequestCard(
                      requestId: requestId,
                      data: data,
                      status: status,
                      onApprove: status == 'pending'
                          ? () => _handleApproval(requestId, data, true)
                          : null,
                      onReject: status == 'pending'
                          ? () => _handleApproval(requestId, data, false)
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(String status) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            status == 'pending' ? Icons.inbox_outlined : Icons.check_circle_outline,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No $status Requests',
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

  Future<void> _handleApproval(String requestId, Map<String, dynamic> request, bool approve) async {
    try {
      print('================ STATION EDIT ${approve ? 'APPROVAL' : 'REJECTION'} ================');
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

      print('✅ Request status updated to: ${approve ? 'approved' : 'rejected'}');
      print('=============================================================================');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approve ? 'Station update approved!' : 'Station update rejected'),
            backgroundColor: approve ? OwnerColors.successGreen : OwnerColors.sosOrange,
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
}

/// Edit request card widget
class _EditRequestCard extends StatelessWidget {
  final String requestId;
  final Map<String, dynamic> data;
  final String status;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const _EditRequestCard({
    required this.requestId,
    required this.data,
    required this.status,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final createdAt = data['createdAt'] as Timestamp?;
    final reviewedAt = data['reviewedAt'] as Timestamp?;
    final dateStr = createdAt != null
        ? DateFormat('MMM dd, yyyy • hh:mm a').format(createdAt.toDate())
        : 'Unknown';
    final reviewedDateStr = reviewedAt != null
        ? DateFormat('MMM dd, yyyy • hh:mm a').format(reviewedAt.toDate())
        : null;

    final currentData = data['currentData'] as Map<String, dynamic>? ?? {};
    final requestedData = data['requestedData'] as Map<String, dynamic>? ?? {};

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
          // Header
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
                Icon(Icons.edit_note, color: _getStatusColor(), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['ownerName'] ?? 'Unknown Owner',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: OwnerColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Submitted: $dateStr',
                        style: const TextStyle(
                          fontSize: 12,
                          color: OwnerColors.textSecondary,
                        ),
                      ),
                      if (reviewedDateStr != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Reviewed: $reviewedDateStr',
                          style: const TextStyle(
                            fontSize: 12,
                            color: OwnerColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _StatusBadge(status: status),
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

          // Action buttons (only for pending)
          if (status == 'pending' && onApprove != null && onReject != null)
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

          // Reviewed by info (for approved/rejected)
          if (status != 'pending' && data['reviewedBy'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Icon(
                    status == 'approved' ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: _getStatusColor(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Reviewed by Admin: ${data['reviewedBy']}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: OwnerColors.textSecondary,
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
      default:
        return OwnerColors.textSecondary;
    }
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
      default:
        return OwnerColors.textSecondary;
    }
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
                        color: oldValue.isEmpty ? OwnerColors.textSecondary : Colors.red.shade700,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, size: 16, color: OwnerColors.textSecondary),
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
                        color: newValue.isEmpty ? OwnerColors.textSecondary : OwnerColors.successGreen,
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

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/owner_colors.dart';

/// Admin page to view filtered list of SOS requests
class AdminSOSListPage extends StatelessWidget {
  final String? statusFilter; // null for all, or 'pending', 'approved', etc.
  final String title;

  const AdminSOSListPage({
    super.key,
    this.statusFilter,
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
        stream: _buildQuery().snapshots(),
        builder: (context, snapshot) {
          print('================ ADMIN SOS LIST ================');
          print('Status Filter: ${statusFilter ?? "ALL"}');
          print('Connection: ${snapshot.connectionState}');
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print('❌ Error: ${snapshot.error}');
            print('================================================');
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final sosRequests = snapshot.data?.docs ?? [];
          print('✅ Found ${sosRequests.length} SOS requests');
          print('================================================');

          if (sosRequests.isEmpty) {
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
                  '${sosRequests.length} ${statusFilter == null ? "Total" : statusFilter!.toUpperCase()} SOS Requests',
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
                  itemCount: sosRequests.length,
                  itemBuilder: (context, index) {
                    final doc = sosRequests[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final sosId = doc.id;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _SOSCard(
                        sosId: sosId,
                        data: data,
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

  Query<Map<String, dynamic>> _buildQuery() {
    var query = FirebaseFirestore.instance
        .collection('sos_requests')
        .orderBy('createdAt', descending: true);

    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter) as Query<Map<String, dynamic>>;
    }

    return query as Query<Map<String, dynamic>>;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sos_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            statusFilter == null ? 'No SOS Requests' : 'No $statusFilter SOS Requests',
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

/// SOS card widget
class _SOSCard extends StatelessWidget {
  final String sosId;
  final Map<String, dynamic> data;

  const _SOSCard({
    required this.sosId,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final createdAt = data['createdAt'] as Timestamp?;
    final dateStr = createdAt != null
        ? DateFormat('MMM dd, yyyy • hh:mm a').format(createdAt.toDate())
        : 'Unknown';
    final status = data['status'] ?? 'unknown';
    final urgency = data['urgency'] ?? 'medium';

    return Container(
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getUrgencyColor(urgency).withOpacity(0.3),
          width: 2,
        ),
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
          // Header with urgency indicator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getUrgencyColor(urgency).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.sos,
                  color: _getUrgencyColor(urgency),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SOS Request',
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _StatusBadge(status: status),
                    const SizedBox(height: 4),
                    _UrgencyBadge(urgency: urgency),
                  ],
                ),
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
                  icon: Icons.person_outline,
                  label: 'User ID',
                  value: data['userId'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Contact',
                  value: data['userPhone'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  value: data['userLocation'] ?? 'N/A',
                ),
                if (data['fleetAssignedTo'] != null) ...[
                  const SizedBox(height: 8),
                  _DetailRow(
                    icon: Icons.local_shipping_outlined,
                    label: 'Assigned Fleet',
                    value: data['fleetAssignedTo'],
                  ),
                ],
                if (data['description'] != null && data['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Description:',
                    style: TextStyle(
                      fontSize: 12,
                      color: OwnerColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['description'],
                    style: const TextStyle(
                      fontSize: 14,
                      color: OwnerColors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getUrgencyColor(String urgency) {
    switch (urgency.toLowerCase()) {
      case 'high':
      case 'critical':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return OwnerColors.textSecondary;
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Color _getColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return OwnerColors.successGreen;
      default:
        return OwnerColors.textSecondary;
    }
  }
}

/// Urgency badge widget
class _UrgencyBadge extends StatelessWidget {
  final String urgency;

  const _UrgencyBadge({required this.urgency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor().withOpacity(0.2),
        border: Border.all(color: _getColor(), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        urgency.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: _getColor(),
        ),
      ),
    );
  }

  Color _getColor() {
    switch (urgency.toLowerCase()) {
      case 'high':
      case 'critical':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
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

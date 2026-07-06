import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/owner_colors.dart';
import '../../../sos/services/sos_service.dart';

/// Fleet Notifications Page
/// Shows notifications and assigned SOS requests in tabs
class FleetNotificationsPage extends StatefulWidget {
  const FleetNotificationsPage({Key? key}) : super(key: key);

  @override
  State<FleetNotificationsPage> createState() => _FleetNotificationsPageState();
}

class _FleetNotificationsPageState extends State<FleetNotificationsPage>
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
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Notifications & SOS"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: OwnerColors.textWhite,
          labelColor: OwnerColors.textWhite,
          unselectedLabelColor: OwnerColors.textWhite.withOpacity(0.7),
          tabs: const [
            Tab(text: 'Notifications'),
            Tab(text: 'Assigned SOS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _NotificationsTab(),
          _AssignedSOSTab(),
        ],
      ),
    );
  }
}

/// Tab showing notifications
class _NotificationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('receiverId', isEqualTo: currentUserId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: OwnerColors.errorRed),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading notifications',
                    style: const TextStyle(
                      fontSize: 16,
                      color: OwnerColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          final notifications = snapshot.data?.docs ?? [];

          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: OwnerColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Notifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: OwnerColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You\'ll see notifications here when you receive them',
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

          return ListView.builder(
            padding: const EdgeInsets.all(OwnerColors.pagePadding),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final doc = notifications[index];
              final data = doc.data() as Map<String, dynamic>;
              return _buildNotificationCard(data);
            },
          );
        },
      );
  }

  Widget _buildNotificationCard(Map<String, dynamic> data) {
    final bool isRead = data['isRead'] ?? false;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRead 
            ? OwnerColors.backgroundWhite 
            : OwnerColors.primaryGreen.withOpacity(0.05),
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
        border: Border.all(
          color: isRead 
              ? Colors.transparent 
              : OwnerColors.primaryGreen.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OwnerColors.cardPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getNotificationIconColor(data['type']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getNotificationIcon(data['type']),
                color: _getNotificationIconColor(data['type']),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data['title'] ?? 'Notification',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isRead ? FontWeight.w500 : FontWeight.w600,
                            color: OwnerColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: OwnerColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['message'] ?? 'No message',
                    style: const TextStyle(
                      fontSize: 14,
                      color: OwnerColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 14,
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
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'sos':
        return Icons.warning_amber_rounded;
      case 'booking':
        return Icons.book;
      case 'payment':
        return Icons.payment;
      case 'alert':
        return Icons.notifications_active;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationIconColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'sos':
        return OwnerColors.sosOrange;
      case 'booking':
        return OwnerColors.customerBlue;
      case 'payment':
        return OwnerColors.successGreen;
      case 'alert':
        return OwnerColors.errorRed;
      default:
        return OwnerColors.primaryGreen;
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Just now';
    try {
      final DateTime dt = (timestamp as Timestamp).toDate();
      final DateTime now = DateTime.now();
      final difference = now.difference(dt);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inHours < 1) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inDays < 1) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return "${dt.day}/${dt.month}/${dt.year}";
      }
    } catch (e) {
      return 'N/A';
    }
  }
}

/// Tab showing assigned SOS requests
class _AssignedSOSTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final String currentFleetUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<QuerySnapshot>(
      stream: SosService().streamAssignedToFleet(currentFleetUid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: OwnerColors.errorRed),
                const SizedBox(height: 16),
                const Text(
                  'Error loading SOS requests',
                  style: TextStyle(
                    fontSize: 16,
                    color: OwnerColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check console for details',
                  style: TextStyle(
                    fontSize: 12,
                    color: OwnerColors.textSecondary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        final sosRequests = snapshot.data?.docs ?? [];

        if (sosRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 64,
                  color: OwnerColors.sosOrange.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No Assigned SOS Requests',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: OwnerColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'SOS requests assigned to you will appear here',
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

        return ListView.builder(
          padding: const EdgeInsets.all(OwnerColors.pagePadding),
          itemCount: sosRequests.length,
          itemBuilder: (context, index) {
            final doc = sosRequests[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildSOSCard(context, doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildSOSCard(BuildContext context, String sosId, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
        border: Border.all(
          color: OwnerColors.sosOrange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openGoogleMapsNavigation(context, data),
          borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
          child: Padding(
            padding: const EdgeInsets.all(OwnerColors.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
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
                          Row(
                            children: [
                              const Icon(
                                Icons.phone,
                                size: 14,
                                color: OwnerColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                data['userPhone'] ?? 'No contact',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: OwnerColors.textSecondary,
                                ),
                              ),
                            ],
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
                
                // Location Row
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: OwnerColors.errorRed,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        data['address'] ?? 'No address provided',
                        style: const TextStyle(
                          fontSize: 14,
                          color: OwnerColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Fuel Type & Urgency Row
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
                
                // Timestamp & Navigate Button
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: OwnerColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatSOSTimestamp(data['createdAt']),
                      style: const TextStyle(
                        fontSize: 12,
                        color: OwnerColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => _openGoogleMapsNavigation(context, data),
                      icon: const Icon(Icons.navigation, size: 16),
                      label: const Text('Navigate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OwnerColors.primaryGreen,
                        foregroundColor: OwnerColors.textWhite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(fontSize: 12),
                      ),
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

  void _openGoogleMapsNavigation(BuildContext context, Map<String, dynamic> data) async {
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location coordinates not available'),
          backgroundColor: OwnerColors.errorRed,
        ),
      );
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return OwnerColors.successGreen;
      case 'in_progress':
        return OwnerColors.customerBlue;
      case 'pending':
        return OwnerColors.sosOrange;
      case 'completed':
        return const Color(0xFF9C27B0);
      default:
        return OwnerColors.textSecondary;
    }
  }

  Color _getUrgencyColor(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'critical':
        return OwnerColors.errorRed;
      case 'high':
        return OwnerColors.sosOrange;
      case 'medium':
        return const Color(0xFFFFA726);
      case 'low':
        return OwnerColors.successGreen;
      default:
        return OwnerColors.textSecondary;
    }
  }

  String _formatSOSTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      final DateTime dt = (timestamp as Timestamp).toDate();
      return "${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return 'N/A';
    }
  }
}

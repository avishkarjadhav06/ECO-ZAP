import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/owner_colors.dart';

/// Admin notification history page showing all sent notifications.
///
/// Design System: Uses centralized OwnerColors for consistency.
class AdminNotificationHistoryPage extends StatelessWidget {
  const AdminNotificationHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: OwnerColors.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: OwnerColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Notification History",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: currentUserId == null
          ? const Center(
              child: Text(
                "Not logged in",
                style: TextStyle(
                  color: OwnerColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .where('senderId', isEqualTo: currentUserId)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: OwnerColors.primaryGreen,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: OwnerColors.errorRed,
                          size: 60,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Error loading notifications",
                          style: const TextStyle(
                            color: OwnerColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error.toString(),
                          style: const TextStyle(
                            color: OwnerColors.textSecondary,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_none,
                          color: OwnerColors.iconSecondary,
                          size: 80,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "No notifications sent yet",
                          style: TextStyle(
                            color: OwnerColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Sent notifications will appear here",
                          style: TextStyle(
                            color: OwnerColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final notifications = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(OwnerColors.pagePadding),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final doc = notifications[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final title = data['title'] ?? 'No title';
                    final message = data['message'] ?? '';
                    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

                    String formattedDate = 'Unknown date';
                    String timeAgo = '';
                    
                    if (createdAt != null) {
                      formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(createdAt);
                      
                      final difference = DateTime.now().difference(createdAt);
                      if (difference.inDays > 0) {
                        timeAgo = '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
                      } else if (difference.inHours > 0) {
                        timeAgo = '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
                      } else if (difference.inMinutes > 0) {
                        timeAgo = '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
                      } else {
                        timeAgo = 'Just now';
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: OwnerColors.elementSpacing),
                      child: Container(
                        padding: const EdgeInsets.all(16),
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
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: OwnerColors.primaryGreen.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                                  ),
                                  child: const Icon(
                                    Icons.notifications,
                                    color: OwnerColors.primaryGreen,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: OwnerColors.elementSpacing),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: OwnerColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        timeAgo,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: OwnerColors.iconSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              message,
                              style: const TextStyle(
                                fontSize: 14,
                                color: OwnerColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: OwnerColors.backgroundLight,
                                borderRadius: BorderRadius.circular(OwnerColors.smallBorderRadius),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: OwnerColors.iconSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    formattedDate,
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
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

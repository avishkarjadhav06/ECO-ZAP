import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/owner_colors.dart';

/// Admin send notification page for broadcasting messages to users.
/// 
/// Design System: Uses centralized OwnerColors for consistency.
class AdminSendNotificationPage extends StatefulWidget {
  const AdminSendNotificationPage({super.key});

  @override
  State<AdminSendNotificationPage> createState() => _AdminSendNotificationPageState();
}

class _AdminSendNotificationPageState extends State<AdminSendNotificationPage> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  
  String _notificationType = "Broadcast"; // Broadcast, Role, Individual
  String _selectedRole = "user";
  String? _selectedUserId;
  bool _scheduleForLater = false;
  
  final List<String> _notificationTypes = [
    "Broadcast",
    "Role",
    "Individual",
  ];
  
  final List<String> _roles = [
    "user",
    "pump_owner",
    "fleet_owner",
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          "Send Notifications",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification Details Section
            _SectionCard(
              title: "Notification Details",
              icon: Icons.edit_notifications,
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: "Notification Title",
                      labelStyle: const TextStyle(color: OwnerColors.textSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                        borderSide: const BorderSide(color: OwnerColors.primaryGreen, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: OwnerColors.sectionSpacing),
                  TextField(
                    controller: _messageController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: "Message",
                      labelStyle: const TextStyle(color: OwnerColors.textSecondary),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                        borderSide: const BorderSide(color: OwnerColors.primaryGreen, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: OwnerColors.sectionSpacing),
            
            // Audience Selection Section
            _SectionCard(
              title: "Audience Selection",
              icon: Icons.people,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _notificationType,
                    decoration: InputDecoration(
                      labelText: "Notification Type",
                      labelStyle: const TextStyle(color: OwnerColors.textSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                        borderSide: const BorderSide(color: OwnerColors.primaryGreen, width: 2),
                      ),
                    ),
                    items: _notificationTypes.map((String type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _notificationType = newValue;
                          _selectedUserId = null; // Reset user selection
                        });
                      }
                    },
                  ),
                  
                  // Show role dropdown if "Role" is selected
                  if (_notificationType == "Role") ...[
                    const SizedBox(height: OwnerColors.sectionSpacing),
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: InputDecoration(
                        labelText: "Select Role",
                        labelStyle: const TextStyle(color: OwnerColors.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                          borderSide: const BorderSide(color: OwnerColors.primaryGreen, width: 2),
                        ),
                      ),
                      items: _roles.map((String role) {
                        String displayName;
                        switch (role) {
                          case 'pump_owner':
                            displayName = 'Pump Owners';
                            break;
                          case 'fleet_owner':
                            displayName = 'Fleet Owners';
                            break;
                          default:
                            displayName = 'Users';
                        }
                        return DropdownMenuItem<String>(
                          value: role,
                          child: Text(displayName),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedRole = newValue;
                          });
                        }
                      },
                    ),
                  ],
                  
                  // Show user selection if "Individual" is selected
                  if (_notificationType == "Individual") ...[
                    const SizedBox(height: OwnerColors.sectionSpacing),
                    FutureBuilder<QuerySnapshot>(
                      future: FirebaseFirestore.instance.collection('users').get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                color: OwnerColors.primaryGreen,
                              ),
                            ),
                          );
                        }
                        
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text(
                            "No users found",
                            style: TextStyle(color: OwnerColors.textSecondary),
                          );
                        }
                        
                        final users = snapshot.data!.docs;
                        
                        return DropdownButtonFormField<String>(
                          value: _selectedUserId,
                          decoration: InputDecoration(
                            labelText: "Select User",
                            labelStyle: const TextStyle(color: OwnerColors.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                              borderSide: const BorderSide(color: OwnerColors.primaryGreen, width: 2),
                            ),
                          ),
                          items: users.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final name = data['fullName'] ?? data['name'] ?? 'Unknown User';
                            final email = data['email'] ?? '';
                            return DropdownMenuItem<String>(
                              value: doc.id,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                  Text(email, style: const TextStyle(fontSize: 12, color: OwnerColors.textSecondary)),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedUserId = newValue;
                            });
                          },
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: OwnerColors.sectionSpacing),
            
            // Schedule Section
            _SectionCard(
              title: "Scheduling",
              icon: Icons.schedule,
              child: SwitchListTile(
                value: _scheduleForLater,
                onChanged: (bool value) {
                  setState(() {
                    _scheduleForLater = value;
                  });
                },
                title: const Text(
                  "Schedule for later",
                  style: TextStyle(
                    color: OwnerColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: const Text(
                  "Send notification at a specific time",
                  style: TextStyle(
                    fontSize: 13,
                    color: OwnerColors.textSecondary,
                  ),
                ),
                activeColor: OwnerColors.primaryGreen,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Send Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sendNotification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: OwnerColors.primaryGreen,
                  foregroundColor: OwnerColors.textWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  "Send Now",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Recent Notifications Section
            const Text(
              "Recent Notifications",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.elementSpacing),
            _buildRecentNotificationsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentNotificationsList() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    
    if (currentUserId == null) {
      return const Center(
        child: Text(
          "Not logged in",
          style: TextStyle(color: OwnerColors.textSecondary),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('senderId', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(
                color: OwnerColors.primaryGreen,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error loading notifications",
              style: const TextStyle(color: OwnerColors.errorRed),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: OwnerColors.backgroundWhite,
              borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
              boxShadow: OwnerColors.standardShadow,
            ),
            child: const Center(
              child: Text(
                "No recent notifications",
                style: TextStyle(
                  color: OwnerColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }

        final notifications = snapshot.data!.docs;

        return Column(
          children: notifications.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title = data['title'] ?? 'No title';
            final message = data['message'] ?? '';
            final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
            
            String timeAgo = 'Just now';
            if (createdAt != null) {
              final difference = DateTime.now().difference(createdAt);
              if (difference.inDays > 0) {
                timeAgo = '${difference.inDays}d ago';
              } else if (difference.inHours > 0) {
                timeAgo = '${difference.inHours}h ago';
              } else if (difference.inMinutes > 0) {
                timeAgo = '${difference.inMinutes}m ago';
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
                child: Row(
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
                        size: 20,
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
                              fontSize: 14,
                              color: OwnerColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message,
                            style: const TextStyle(
                              fontSize: 12,
                              color: OwnerColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            timeAgo,
                            style: const TextStyle(
                              fontSize: 11,
                              color: OwnerColors.iconSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _sendNotification() async {
    if (_titleController.text.trim().isEmpty || _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please fill in all fields"),
          backgroundColor: OwnerColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
          ),
        ),
      );
      return;
    }

    // Validate Individual notification has a user selected
    if (_notificationType == "Individual" && _selectedUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please select a user for individual notification"),
          backgroundColor: OwnerColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
          ),
        ),
      );
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("You must be logged in to send notifications"),
          backgroundColor: OwnerColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
          ),
        ),
      );
      return;
    }

    try {
      // Prepare notification data based on type
      Map<String, dynamic> notificationData = {
        "title": _titleController.text.trim(),
        "message": _messageController.text.trim(),
        "senderId": currentUser.uid,
        "createdAt": FieldValue.serverTimestamp(),
        "isRead": false,
      };

      // Add type-specific fields
      if (_notificationType == "Broadcast") {
        notificationData["type"] = "broadcast";
      } else if (_notificationType == "Role") {
        notificationData["type"] = "role";
        notificationData["receiverRole"] = _selectedRole;
      } else if (_notificationType == "Individual") {
        notificationData["type"] = "individual";
        notificationData["receiverId"] = _selectedUserId;
      }

      // Save to Firestore
      await FirebaseFirestore.instance.collection('notifications').add(notificationData);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Notification sent successfully!"),
            backgroundColor: OwnerColors.successGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
            ),
          ),
        );
      }

      // Clear form
      _titleController.clear();
      _messageController.clear();
      setState(() {
        _notificationType = "Broadcast";
        _selectedRole = "user";
        _selectedUserId = null;
        _scheduleForLater = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error sending notification: ${e.toString()}"),
            backgroundColor: OwnerColors.errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
            ),
          ),
        );
      }
    }
  }

}

/// Section card widget
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(OwnerColors.cardPadding),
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
              Icon(icon, color: OwnerColors.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: OwnerColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: OwnerColors.sectionSpacing),
          child,
        ],
      ),
    );
  }
}

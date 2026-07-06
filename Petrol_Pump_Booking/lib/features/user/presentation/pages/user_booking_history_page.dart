import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../models/station_booking_model.dart';
import '../../services/booking_service.dart';

/// Page showing user's booking history
class UserBookingHistoryPage extends StatelessWidget {
  const UserBookingHistoryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const Color primaryColor = Color(0xFF2E7D32);
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: BookingService().streamUserBookings(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Trigger rebuild
                      (context as Element).markNeedsBuild();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'No Bookings Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your booking history will appear here',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final booking = StationBookingModel.fromFirestore(docs[index]);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildBookingCard(context, booking),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, StationBookingModel booking) {
    // Determine icon and color based on type
    IconData icon;
    Color iconColor;
    String displayType;

    switch (booking.type) {
      case 'fuel':
        icon = Icons.local_gas_station;
        iconColor = Colors.orange;
        displayType = booking.fuelType?.toUpperCase() ?? 'Fuel';
        break;
      case 'ev':
        icon = Icons.ev_station;
        iconColor = Colors.green;
        displayType = 'EV Charging';
        break;
      case 'cng':
        icon = Icons.gas_meter;
        iconColor = Colors.blue;
        displayType = 'CNG';
        break;
      default:
        icon = Icons.local_gas_station;
        iconColor = Colors.grey;
        displayType = 'Booking';
    }

    // Format date
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');
    final createdDate = dateFormat.format(booking.createdAt);
    final createdTime = timeFormat.format(booking.createdAt);

    // Status color
    Color statusColor;
    String statusText;
    switch (booking.status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'Pending';
        break;
      case 'approved':
        statusColor = Colors.blue;
        statusText = 'Approved';
        break;
      case 'completed':
        statusColor = Colors.green;
        statusText = 'Completed';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusText = 'Rejected';
        break;
      default:
        statusColor = Colors.grey;
        statusText = booking.status;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayType,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.stationName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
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
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Booking details
            if (booking.quantity != null) ...[
              _buildDetailRow(
                Icons.water_drop_outlined,
                'Quantity',
                '${booking.quantity} Liters',
              ),
              const SizedBox(height: 8),
            ],
            
            if (booking.type == 'ev' && booking.bookingDate != null && booking.bookingTime != null) ...[
              _buildDetailRow(
                Icons.calendar_today,
                'Booking Date',
                dateFormat.format(booking.bookingDate!),
              ),
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.access_time,
                'Booking Time',
                booking.bookingTime!,
              ),
              const SizedBox(height: 8),
            ],
            
            _buildDetailRow(
              Icons.schedule,
              'Booked On',
              '$createdDate at $createdTime',
            ),
            
            if (booking.approvedAt != null) ...[
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.check_circle_outline,
                'Approved On',
                '${dateFormat.format(booking.approvedAt!)} at ${timeFormat.format(booking.approvedAt!)}',
              ),
            ],
            
            if (booking.completedAt != null) ...[
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.done_all,
                'Completed On',
                '${dateFormat.format(booking.completedAt!)} at ${timeFormat.format(booking.completedAt!)}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

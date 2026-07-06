import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' show cos, sqrt, asin;
import '../models/station_booking_model.dart';

/// Service for managing station bookings
class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a new booking
  Future<void> createBooking(StationBookingModel booking) async {
    try {
      print('==================================================');
      print('📤 FIREBASE WRITE: Creating Booking');
      print('User ID: ${booking.userId}');
      print('Station ID: ${booking.stationId}');
      print('Type: ${booking.type}');
      print('==================================================');

      await _firestore.collection('bookings').add(booking.toFirestore());

      print('✅ FIREBASE SUCCESS: Booking Created');
    } catch (e) {
      print('❌ FIREBASE ERROR: Failed to create booking');
      print('Error: $e');
      rethrow;
    }
  }

  /// Get nearby stations within radius (in km)
  Future<List<StationModel>> getNearbyStations({
    required double userLat,
    required double userLng,
    required String type,
    double radiusKm = 15.0,
  }) async {
    try {
      print('==================================================');
      print('📡 FIRESTORE QUERY: Fetching Nearby Stations');
      print('User Location: ($userLat, $userLng)');
      print('Type: $type');
      print('Radius: $radiusKm km');
      print('==================================================');

      final snapshot = await _firestore
          .collection('fuel_stations')
          .where('type', isEqualTo: type)
          .get();

      final stations = <StationModel>[];
      
      for (var doc in snapshot.docs) {
        final station = StationModel.fromFirestore(doc);
        final distance = _calculateDistance(
          userLat,
          userLng,
          station.latitude,
          station.longitude,
        );

        if (distance <= radiusKm) {
          stations.add(station.copyWith(distance: distance));
        }
      }

      // Sort by distance
      stations.sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));

      print('📊 Found ${stations.length} stations within $radiusKm km');
      return stations;
    } catch (e) {
      print('❌ FIRESTORE ERROR: Failed to fetch stations');
      print('Error: $e');
      rethrow;
    }
  }

  /// Calculate distance between two coordinates using Haversine formula
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  /// Stream user bookings
  Stream<QuerySnapshot> streamUserBookings(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Stream pending bookings for owner
  Stream<QuerySnapshot> streamPendingBookings() {
    return _firestore
        .collection('bookings')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Stream approved bookings for owner
  Stream<QuerySnapshot> streamApprovedBookings() {
    return _firestore
        .collection('bookings')
        .where('status', isEqualTo: 'approved')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Stream completed bookings for owner
  Stream<QuerySnapshot> streamCompletedBookings() {
    return _firestore
        .collection('bookings')
        .where('status', isEqualTo: 'completed')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Approve booking
  Future<void> approveBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'approved',
        'approvedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Booking $bookingId approved');
    } catch (e) {
      print('❌ Failed to approve booking: $e');
      rethrow;
    }
  }

  /// Complete booking
  Future<void> completeBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Booking $bookingId completed');
    } catch (e) {
      print('❌ Failed to complete booking: $e');
      rethrow;
    }
  }

  /// Reject booking
  Future<void> rejectBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'rejected',
      });
      print('✅ Booking $bookingId rejected');
    } catch (e) {
      print('❌ Failed to reject booking: $e');
      rethrow;
    }
  }
}

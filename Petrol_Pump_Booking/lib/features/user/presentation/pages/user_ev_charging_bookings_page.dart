import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart';
import 'package:petrol_pump_booking/features/maps/data/models/nearby_search_model.dart';
import 'package:petrol_pump_booking/core/utils/location_permission_handler.dart';

class EvChargingBookingsPage extends StatefulWidget {
  const EvChargingBookingsPage({super.key});

  @override
  State<EvChargingBookingsPage> createState() => _EvChargingBookingsPageState();
}

class _EvChargingBookingsPageState extends State<EvChargingBookingsPage> {
  bool _isLoading = false;
  List<Results> _stations = [];
  String? _errorMessage;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _fetchNearbyStations();
  }

  Future<void> _fetchNearbyStations() async {
    print('[Booking API] Fetching nearby EV charging stations...');

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await determinePosition();
      _currentPosition = position;

      print('[Booking API] Latitude: ${position.latitude}');
      print('[Booking API] Longitude: ${position.longitude}');

      final response = await ApiServices().getNearbySearch(
        position.latitude,
        position.longitude,
        'EV charging station',
      );

      print('[Booking API] Results count: ${response.results?.length ?? 0}');
      print('[Booking API] Status: ${response.status}');

      setState(() {
        _stations = response.results ?? [];
        _isLoading = false;
      });
    } on GooglePlacesApiException catch (e) {
      print('[Booking API] GooglePlacesApiException: ${e.status}');
      print('[Booking API] Error message: ${e.errorMessage}');
      print('[Booking API] Is billing error: ${e.isBillingError}');

      setState(() {
        _isLoading = false;
        _errorMessage = e.isBillingError
            ? 'Search is currently unavailable. Please enable billing in Google Cloud Console.'
            : 'Search failed: ${e.errorMessage ?? e.status}';
      });
    } catch (error) {
      print('[Booking API] Error: $error');

      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to fetch stations: $error';
      });
    }
  }

  double _calculateDistance(double lat, double lng) {
    if (_currentPosition == null) return 0.0;

    final distanceInMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      lat,
      lng,
    );

    return distanceInMeters / 1000;
  }

  void _showBookingDialog(Results station) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Date & Time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(station.name ?? 'Station'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showPaymentDialog(station);
              },
              child: const Text('Continue to Payment'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentDialog(Results station) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Complete your payment'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Booking Confirmed!')),
                );
              },
              child: const Text('Pay Now'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.red.shade100,
            child: Row(
              children: [
                const Icon(Icons.error, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => setState(() => _errorMessage = null),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Failed to load stations'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchNearbyStations,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_stations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.ev_station_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No EV charging stations found nearby'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchNearbyStations,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchNearbyStations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _stations.length,
        itemBuilder: (context, index) {
          final station = _stations[index];
          return _buildStationCard(station);
        },
      ),
    );
  }

  Widget _buildStationCard(Results station) {
    final lat = station.geometry?.location?.lat ?? 0.0;
    final lng = station.geometry?.location?.lng ?? 0.0;
    final distance = _calculateDistance(lat, lng);
    final isOpen = station.openingHours?.openNow ?? false;
    final rating = station.rating ?? 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    station.name ?? 'Unknown Station',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOpen ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isOpen ? 'Open' : 'Closed',
                    style: TextStyle(
                      color:
                          isOpen ? Colors.green.shade700 : Colors.red.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              station.vicinity ?? 'Address not available',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${distance.toStringAsFixed(1)} km',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.star, size: 16, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildFuelChip('EV Charging', Colors.blue),
                _buildFuelChip('Electric Vehicle', Colors.green),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '₹15/kWh',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      _isLoading ? null : () => _showBookingDialog(station),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Book Now'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelChip(String label, Color color) {
    return Chip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 11),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

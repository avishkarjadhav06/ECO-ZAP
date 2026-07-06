import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Demo booking page with static station data and Fuel/CNG/EV tabs
class DemoBookingPage extends StatefulWidget {
  const DemoBookingPage({Key? key}) : super(key: key);

  @override
  State<DemoBookingPage> createState() => _DemoBookingPageState();
}

class _DemoBookingPageState extends State<DemoBookingPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Static Petrol Stations Data
  final List<Map<String, dynamic>> petrolStations = [
    {
      "name": "Indian Oil – Dhayari Phata",
      "lat": 18.4472,
      "lng": 73.8231,
      "area": "Dhayari Phata"
    },
    {
      "name": "Bharat Petroleum – Narhe Road",
      "lat": 18.4556,
      "lng": 73.8259,
      "area": "Narhe"
    },
    {
      "name": "HP – Sinhagad Road",
      "lat": 18.4665,
      "lng": 73.8127,
      "area": "Vadgaon Budruk"
    },
    {
      "name": "Jio BP – Wadgaon Budruk",
      "lat": 18.4738,
      "lng": 73.8059,
      "area": "Wadgaon"
    },
    {
      "name": "Shell – Katraj",
      "lat": 18.4570,
      "lng": 73.8603,
      "area": "Katraj"
    },
  ];

  // Static CNG Stations Data
  final List<Map<String, dynamic>> cngStations = [
    {
      "name": "MGL CNG – Sinhagad Road",
      "lat": 18.4701,
      "lng": 73.8125,
      "area": "Sinhagad Road"
    },
    {
      "name": "MGL CNG – Katraj",
      "lat": 18.4565,
      "lng": 73.8612,
      "area": "Katraj"
    },
    {
      "name": "MGL CNG – Dhayari",
      "lat": 18.4489,
      "lng": 73.8241,
      "area": "Dhayari"
    },
    {
      "name": "MGL CNG – Warje",
      "lat": 18.4812,
      "lng": 73.8032,
      "area": "Warje"
    },
  ];

  // Static EV Charging Stations Data
  final List<Map<String, dynamic>> evStations = [
    {
      "name": "Tata Power EZ Charge – Katraj",
      "lat": 18.4578,
      "lng": 73.8625,
      "area": "Katraj"
    },
    {
      "name": "Ather Grid – Sinhagad Road",
      "lat": 18.4692,
      "lng": 73.8118,
      "area": "Sinhagad Road"
    },
    {
      "name": "Statiq EV Charger – Warje",
      "lat": 18.4825,
      "lng": 73.8045,
      "area": "Warje"
    },
    {
      "name": "Ola Electric – Dhayari",
      "lat": 18.4495,
      "lng": 73.8255,
      "area": "Dhayari"
    },
  ];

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
    final theme = Theme.of(context);
    const Color primaryColor = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: const Text(
          'Book Fuel Services',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: 'Fuel'),
            Tab(text: 'CNG'),
            Tab(text: 'EV Charging'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFuelTab(),
          _buildCNGTab(),
          _buildEVTab(),
        ],
      ),
    );
  }

  /// Fuel tab - shows static petrol stations
  Widget _buildFuelTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: petrolStations.length,
      itemBuilder: (context, index) {
        final station = petrolStations[index];
        return _buildStationCard(
          stationData: station,
          icon: Icons.local_gas_station,
          iconColor: Colors.orange,
          onBook: () => _showFuelBookingDialog(station),
        );
      },
    );
  }

  /// EV tab - shows static EV charging stations
  Widget _buildEVTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: evStations.length,
      itemBuilder: (context, index) {
        final station = evStations[index];
        return _buildStationCard(
          stationData: station,
          icon: Icons.ev_station,
          iconColor: Colors.green,
          onBook: () => _showEVBookingDialog(station),
        );
      },
    );
  }

  /// CNG tab - shows static CNG stations
  Widget _buildCNGTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cngStations.length,
      itemBuilder: (context, index) {
        final station = cngStations[index];
        return _buildStationCard(
          stationData: station,
          icon: Icons.gas_meter,
          iconColor: Colors.blue,
          onBook: () => _showCNGBookingDialog(station),
        );
      },
    );
  }

  /// Build station card widget
  Widget _buildStationCard({
    required Map<String, dynamic> stationData,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onBook,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
                        stationData['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            stationData['area'] ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.pin_drop,
                  size: 16,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  'Lat: ${stationData['lat']}, Lng: ${stationData['lng']}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: iconColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Book Now',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show fuel booking dialog
  void _showFuelBookingDialog(Map<String, dynamic> station) {
    String selectedFuelType = 'Petrol';
    final quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Book Fuel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              station['name'] ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Fuel Type',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            StatefulBuilder(
              builder: (context, setDialogState) => DropdownButtonFormField<String>(
                value: selectedFuelType,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                items: ['Petrol', 'Diesel'].map((fuel) {
                  return DropdownMenuItem(
                    value: fuel,
                    child: Text(fuel),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedFuelType = value!;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Quantity (Liters)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter quantity',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quantity = double.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid quantity'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext);
              await _createFuelBooking(station, selectedFuelType, quantity);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Booking'),
          ),
        ],
      ),
    );
  }

  /// Show EV booking dialog
  void _showEVBookingDialog(Map<String, dynamic> station) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Book EV Charging'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                station['name'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Select Date',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (date != null) {
                    setDialogState(() {
                      selectedDate = date;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Time',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (time != null) {
                    setDialogState(() {
                      selectedTime = time;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        selectedTime.format(context),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _createEVBooking(station, selectedDate, selectedTime);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }

  /// Show CNG booking dialog
  void _showCNGBookingDialog(Map<String, dynamic> station) {
    final quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Book CNG'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              station['name'] ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Quantity (Liters)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter quantity',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quantity = double.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid quantity'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext);
              await _createCNGBooking(station, quantity);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Booking'),
          ),
        ],
      ),
    );
  }

  /// Create fuel booking
  Future<void> _createFuelBooking(
    Map<String, dynamic> station,
    String fuelType,
    double quantity,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      // Get user data
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final userData = userDoc.data() ?? {};

      // Save to Firestore
      await FirebaseFirestore.instance.collection('bookings').add({
        'userId': user.uid,
        'userName': userData['fullName'] ?? 'User',
        'userPhone': userData['phone'] ?? '',
        'stationName': station['name'],
        'stationLat': station['lat'],
        'stationLng': station['lng'],
        'type': 'fuel',
        'fuelType': fuelType.toLowerCase(),
        'quantity': quantity,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking created successfully for ${station['name']}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Create EV booking
  Future<void> _createEVBooking(
    Map<String, dynamic> station,
    DateTime date,
    TimeOfDay time,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      // Get user data
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final userData = userDoc.data() ?? {};

      // Save to Firestore
      await FirebaseFirestore.instance.collection('bookings').add({
        'userId': user.uid,
        'userName': userData['fullName'] ?? 'User',
        'userPhone': userData['phone'] ?? '',
        'stationName': station['name'],
        'stationLat': station['lat'],
        'stationLng': station['lng'],
        'type': 'ev',
        'bookingDate': Timestamp.fromDate(date),
        'bookingTime': time.format(context),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('EV charging booked successfully at ${station['name']}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Create CNG booking
  Future<void> _createCNGBooking(
    Map<String, dynamic> station,
    double quantity,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      // Get user data
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final userData = userDoc.data() ?? {};

      // Save to Firestore
      await FirebaseFirestore.instance.collection('bookings').add({
        'userId': user.uid,
        'userName': userData['fullName'] ?? 'User',
        'userPhone': userData['phone'] ?? '',
        'stationName': station['name'],
        'stationLat': station['lat'],
        'stationLng': station['lng'],
        'type': 'cng',
        'quantity': quantity,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CNG booked successfully at ${station['name']}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

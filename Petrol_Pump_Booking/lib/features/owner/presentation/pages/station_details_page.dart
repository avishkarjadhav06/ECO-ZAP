import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StationDetailsPage extends StatefulWidget {
  const StationDetailsPage({super.key});

  @override
  State<StationDetailsPage> createState() => _StationDetailsPageState();
}

class _StationDetailsPageState extends State<StationDetailsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Controllers for edit form
  final _stationNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _openingTimeController = TextEditingController();
  final _closingTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _logStationFetch();
  }

  @override
  void dispose() {
    _stationNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    super.dispose();
  }

  void _logStationFetch() {
    final user = _auth.currentUser;
    print('================ STATION FETCH ================');
    print('Owner UID: ${user?.uid ?? "NULL"}');
    print('Fetching from: users/${user?.uid}');
    print('===============================================');
  }

  /// Pre-fill controllers with current data
  void _prefillControllers(Map<String, dynamic> data) {
    _stationNameController.text = data['stationName'] ?? '';
    _phoneController.text = data['phone'] ?? '';
    _addressController.text = data['address'] ?? '';
    _cityController.text = data['city'] ?? '';
    _stateController.text = data['state'] ?? '';
    _pincodeController.text = data['pincode'] ?? '';
    _openingTimeController.text = data['openingTime'] ?? '';
    _closingTimeController.text = data['closingTime'] ?? '';
  }

  /// Show edit dialog - prefills current data for editing
  void _showEditDialog(Map<String, dynamic> currentData) {
    // Prefill controllers with current data
    _prefillControllers(currentData);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Station Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEditField('Station Name', _stationNameController, Icons.business),
              _buildEditField('Phone', _phoneController, Icons.phone, keyboardType: TextInputType.phone),
              _buildEditField('Address', _addressController, Icons.location_on),
              _buildEditField('City', _cityController, Icons.location_city),
              _buildEditField('State', _stateController, Icons.map),
              _buildEditField('Pincode', _pincodeController, Icons.pin_drop, keyboardType: TextInputType.number),
              _buildEditField('Opening Time', _openingTimeController, Icons.access_time),
              _buildEditField('Closing Time', _closingTimeController, Icons.access_time_filled),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _submitEditRequest(context, currentData),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, IconData icon, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  /// Submit edit request to admin for approval (does NOT update users document)
  Future<void> _submitEditRequest(BuildContext dialogContext, Map<String, dynamic> currentData) async {
    // Validation
    if (_stationNameController.text.trim().isEmpty) {
      _showSnackBar('Station name cannot be empty');
      return;
    }
    if (_phoneController.text.trim().length != 10) {
      _showSnackBar('Phone must be 10 digits');
      return;
    }
    if (_addressController.text.trim().isEmpty) {
      _showSnackBar('Address cannot be empty');
      return;
    }
    if (_pincodeController.text.trim().length != 6) {
      _showSnackBar('Pincode must be 6 digits');
      return;
    }

    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      print('================ STATION EDIT REQUEST ================');
      print('Creating edit request for UID: ${user.uid}');

      // Build requested data
      final requestedData = {
        'stationName': _stationNameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'openingTime': _openingTimeController.text.trim(),
        'closingTime': _closingTimeController.text.trim(),
      };

      // Build current data snapshot
      final currentDataSnapshot = {
        'stationName': currentData['stationName'] ?? '',
        'phone': currentData['phone'] ?? '',
        'address': currentData['address'] ?? '',
        'city': currentData['city'] ?? '',
        'state': currentData['state'] ?? '',
        'pincode': currentData['pincode'] ?? '',
        'openingTime': currentData['openingTime'] ?? '',
        'closingTime': currentData['closingTime'] ?? '',
      };

      // Create edit request document
      await _firestore.collection('station_edit_requests').add({
        'ownerId': user.uid,
        'ownerName': currentData['fullName'] ?? currentData['name'] ?? 'Unknown Owner',
        'currentData': currentDataSnapshot,
        'requestedData': requestedData,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'reviewedAt': null,
        'reviewedBy': null,
      });

      print('✅ Edit request created successfully');
      print('Status: pending');
      print('======================================================');

      Navigator.pop(dialogContext);
      _showSnackBar('Update request sent to admin for approval', isError: false);
    } catch (e) {
      print('================ EDIT REQUEST ERROR ================');
      print(e.toString());
      print('====================================================');
      _showSnackBar('Failed to submit request: $e');
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    // Error: No user logged in
    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F4),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF4F6F4),
          elevation: 0,
          centerTitle: true,
          title: const Text("Station Details"),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              const Text(
                'No user logged in',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6F4),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Station Details",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        leading: const BackButton(color: Colors.black87),
        actions: [
          StreamBuilder<DocumentSnapshot>(
            stream: _firestore.collection('users').doc(user.uid).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const SizedBox();
              }
              return IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.black87),
                onPressed: () {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  _showEditDialog(data);
                },
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('users').doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (snapshot.hasError) {
            print('================ STATION ERROR ================');
            print(snapshot.error.toString());
            print('===============================================');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading station: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            );
          }

          // Document does not exist
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange.shade300),
                    const SizedBox(height: 16),
                    const Text(
                      'Station profile not found',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Navigate to create station page
                        _showSnackBar('Create station functionality coming soon', isError: false);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create Station Profile'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Display station data
          final data = snapshot.data!.data() as Map<String, dynamic>;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildBasicInfoCard(data),
                const SizedBox(height: 20),
                _buildOperatingHoursCard(data),
                const SizedBox(height: 20),
                _buildFuelTypesCard(data),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- BASIC INFORMATION ----------------

  Widget _buildBasicInfoCard(Map<String, dynamic> data) {
    return _buildMainCard(
      title: "Basic Information",
      child: Column(
        children: [
          _InfoField(
            label: "Station Name",
            icon: Icons.local_gas_station,
            value: data['stationName'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "Owner Name",
            icon: Icons.person,
            value: data['ownerName'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "Phone Number",
            icon: Icons.phone_outlined,
            value: data['phone'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "Email",
            icon: Icons.email_outlined,
            value: data['email'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "Address",
            icon: Icons.location_on_outlined,
            value: data['address'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "City",
            icon: Icons.location_city,
            value: data['city'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "State",
            icon: Icons.map,
            value: data['state'] ?? '',
          ),
          const SizedBox(height: 14),
          _InfoField(
            label: "Pincode",
            icon: Icons.pin_drop,
            value: data['pincode'] ?? '',
          ),
        ],
      ),
    );
  }

  // ---------------- FUEL TYPES ----------------

  Widget _buildFuelTypesCard(Map<String, dynamic> data) {
    final fuelTypes = data['fuelTypes'] as List<dynamic>? ?? [];
    
    if (fuelTypes.isEmpty) {
      return _buildMainCard(
        title: "Fuel Types",
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'No fuel types configured',
              style: TextStyle(color: Colors.black54),
            ),
          ),
        ),
      );
    }

    return _buildMainCard(
      title: "Fuel Types",
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: fuelTypes.map((fuelType) {
          return Chip(
            avatar: const Icon(Icons.local_gas_station, size: 18),
            label: Text(fuelType.toString()),
            backgroundColor: Colors.green.shade50,
          );
        }).toList(),
      ),
    );
  }

  // ---------------- OPERATING HOURS ----------------

  Widget _buildOperatingHoursCard(Map<String, dynamic> data) {
    final openingTime = data['openingTime'] ?? '';
    final closingTime = data['closingTime'] ?? '';
    
    return _buildMainCard(
      title: "Operating Hours",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, size: 20, color: Colors.green),
              const SizedBox(width: 12),
              const Text(
                'Opening Time: ',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              Text(
                openingTime.isEmpty ? 'Not set' : openingTime,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.access_time_filled, size: 20, color: Colors.red),
              const SizedBox(width: 12),
              const Text(
                'Closing Time: ',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              Text(
                closingTime.isEmpty ? 'Not set' : closingTime,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- COMMON CARD ----------------

  Widget _buildMainCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ---------------- INFO FIELD ----------------

class _InfoField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  const _InfoField({
    required this.label,
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.grey),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------- SERVICE ITEM ----------------

class _ServiceItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ServiceItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.green.shade700, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            "Available",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

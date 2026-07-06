import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart';
import 'package:petrol_pump_booking/features/maps/data/models/get_places.dart';
import 'package:petrol_pump_booking/features/maps/data/models/nearby_search_model.dart';
import 'package:petrol_pump_booking/core/config/api_keys.dart';
import 'package:petrol_pump_booking/core/utils/location_permission_handler.dart';
import 'package:petrol_pump_booking/features/maps/utils/marker_icon.dart';
import 'package:petrol_pump_booking/features/maps/presentation/pages/nearby_search_page.dart'
    show buildNearbySearchMarkers, showNearbySearchBottomSheet, GooglePlacesApiException;

/// Page displaying nearby fuel stations on a map.
class StationsPage extends StatefulWidget {
  const StationsPage({super.key});

  @override
  State<StationsPage> createState() => _StationsPageState();
}

/// State for stations page managing map and station search.
class _StationsPageState extends State<StationsPage> {
  late GoogleMapController _googleMapController;

  final TextEditingController _searchPlaceController = TextEditingController();
  GetPlaces _getPlaces = GetPlaces();

  CameraPosition? _initialPosition;
  LatLng? _currentLatLng;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  final List<LatLng> _polylineCoordinates = [];
  final PolylinePoints _polylinePoints = PolylinePoints();

  StreamSubscription<Position>? _positionSubscription;
  BitmapDescriptor? _liveLocationMarker;

  bool _isNearbyLoading = false;
  String _selectedFilter = 'All';
  String? _apiErrorMessage;
  bool _showApiError = false;

  Timer? _periodicRefreshTimer;
  LatLng? _lastRefreshLocation;
  static const double _refreshDistanceThreshold = 50.0;

  bool _isListView = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    print('[StationsPage] Initializing...');
    await _loadLiveMarker();
    await _setInitialLocation();
    if (!mounted) return;
    _startLiveLocation();
    _loadNearbyStations();
    _startPeriodicRefresh();
    print('[StationsPage] Initialization complete');
  }

  Future<void> _loadLiveMarker() async {
    try {
      _liveLocationMarker =
          await getBytesFromAsset('assets/live_location_icon.png', 90);
    } catch (_) {
      _liveLocationMarker = null;
    }
  }

  Future<void> _setInitialLocation() async {
    try {
      final pos = await determinePosition();
      _currentLatLng = LatLng(pos.latitude, pos.longitude);
      _initialPosition = CameraPosition(target: _currentLatLng!, zoom: 15);
      _upsertLiveMarker(_currentLatLng!);
      setState(() {});
    } catch (_) {
      setState(() {
        _initialPosition = const CameraPosition(target: LatLng(0, 0), zoom: 2);
      });
    }
  }

  void _startLiveLocation() {
    print('[StationsPage] Starting live location tracking...');
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 4,
    );

    _positionSubscription?.cancel();
    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (pos) {
        final latLng = LatLng(pos.latitude, pos.longitude);
        print('[Location] Updated: ${latLng.latitude}, ${latLng.longitude}');
        _currentLatLng = latLng;
        _upsertLiveMarker(latLng);
        _checkAndRefreshStations(latLng);
        if (mounted) setState(() {});
      },
    );
  }

  void _checkAndRefreshStations(LatLng newLocation) {
    if (_lastRefreshLocation == null) {
      print('[StationsPage] First location update, setting last refresh location');
      _lastRefreshLocation = newLocation;
      return;
    }

    final distance = Geolocator.distanceBetween(
      _lastRefreshLocation!.latitude,
      _lastRefreshLocation!.longitude,
      newLocation.latitude,
      newLocation.longitude,
    );

    print('[Movement] Distance from last refresh: ${distance.toStringAsFixed(2)} meters');

    if (distance >= _refreshDistanceThreshold) {
      print('[Movement] Threshold exceeded (${_refreshDistanceThreshold}m), refreshing stations...');
      _lastRefreshLocation = newLocation;
      _loadNearbyStations(filter: _selectedFilter);
    }
  }

  void _startPeriodicRefresh() {
    print('[StationsPage] Starting periodic refresh (every 45 seconds)...');
    _periodicRefreshTimer?.cancel();
    _periodicRefreshTimer = Timer.periodic(const Duration(seconds: 45), (timer) {
      if (_currentLatLng != null && !_isNearbyLoading) {
        print('[Periodic] Triggering automatic station refresh');
        _loadNearbyStations(filter: _selectedFilter);
      } else if (_isNearbyLoading) {
        print('[Periodic] Skipping refresh - API call already in progress');
      }
    });
  }

  void _upsertLiveMarker(LatLng latLng) {
    _markers.removeWhere((m) => m.markerId.value == 'live');
    _markers.add(
      Marker(
        markerId: const MarkerId('live'),
        position: latLng,
        icon: _liveLocationMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );
  }

  Future<void> _loadNearbyStations({String filter = 'All'}) async {
    if (_currentLatLng == null) {
      print('[API] Cannot load stations - current location is null');
      return;
    }

    print('[API] Loading nearby stations - Filter: $filter, Location: ${_currentLatLng!.latitude}, ${_currentLatLng!.longitude}');

    setState(() {
      _isNearbyLoading = true;
      _showApiError = false;
      _apiErrorMessage = null;
    });

    try {
      String keyword;
      bool? openNow;

      switch (filter) {
        case 'CNG':
          keyword = 'CNG station';
          break;
        case 'EV Charging':
          keyword = 'EV charging station';
          break;
        case 'Open Now':
          keyword = 'petrol pump';
          openNow = true;
          break;
        default:
          keyword = 'petrol pump';
      }

      print('[API] Calling getNearbySearch with keyword: "$keyword", openNow: $openNow');

      final NearBySearchModel res = await ApiServices().getNearbySearch(
        _currentLatLng!.latitude,
        _currentLatLng!.longitude,
        keyword,
        openNow: openNow,
      );

      print('[API] Response received - Results count: ${res.results?.length ?? 0}');

      final newMarkers = buildNearbySearchMarkers(
        res,
        markerIdPrefix: 'nearby_',
      );

      print('[Markers] Removing old nearby markers and adding ${newMarkers.length} new markers');

      _markers.removeWhere((m) => m.markerId.value.startsWith('nearby_'));
      _markers.addAll(newMarkers);

      print('[StationsPage] Nearby stations fetched successfully');
      print('[StationsPage] Marker count: ${_markers.length}');

      if (mounted) {
        setState(() {
          _showApiError = false;
          _apiErrorMessage = null;
        });
      }

      print('[API] Nearby stations loaded successfully');
    } catch (error) {
      print('[API] Error occurred: $error');
      print('[StationsPage] API Failure detected');
      print('[StationsPage] Billing error: ${error is GooglePlacesApiException ? error.isBillingError : false}');

      String errorMsg;
      bool shouldShowError = false;

      if (error is GooglePlacesApiException && error.isBillingError) {
        errorMsg = 'Search is currently unavailable. Please enable billing in Google Cloud Console.';
        shouldShowError = true;
        print('[API] Billing error detected');
      } else if (error.toString().contains('REQUEST_DENIED') ||
          error.toString().contains('OVER_QUERY_LIMIT') ||
          error.toString().toLowerCase().contains('billing')) {
        errorMsg = 'Search is currently unavailable. Please enable billing in Google Cloud Console.';
        shouldShowError = true;
        print('[API] API restriction error detected');
      } else {
        errorMsg = 'Search failed: ${error.toString()}';
        shouldShowError = false;
        print('[API] General error: $error');
      }

      if (mounted && shouldShowError) {
        setState(() {
          _showApiError = true;
          _apiErrorMessage = errorMsg;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNearbyLoading = false;
        });
      }
    }
  }

  Future<void> _searchNearbyStations(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Please Enter Place Name"),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }

    if (_currentLatLng == null) return;

    print('[Search] User searching for: "$trimmed"');

    setState(() {
      _isNearbyLoading = true;
      _showApiError = false;
      _apiErrorMessage = null;
    });

    try {
      print('[Search] Calling getNearbySearch API...');

      final NearBySearchModel res = await ApiServices().getNearbySearch(
        _currentLatLng!.latitude,
        _currentLatLng!.longitude,
        trimmed,
      );

      print('[Search] Search results received - Count: ${res.results?.length ?? 0}');

      final newMarkers = buildNearbySearchMarkers(
        res,
        markerIdPrefix: 'nearby_',
      );

      print('[Search] Updating markers - Adding ${newMarkers.length} markers');

      _markers.removeWhere((m) => m.markerId.value.startsWith('nearby_'));
      _markers.addAll(newMarkers);

      if (mounted) {
        setState(() {
          _isNearbyLoading = false;
          _showApiError = false;
          _apiErrorMessage = null;
        });
      }

      if (!mounted) return;

      await showNearbySearchBottomSheet(
        context: context,
        nearBySearchModel: res,
        googleMapController: _googleMapController,
      );

      if (!mounted) return;

      _searchPlaceController.clear();
      _getPlaces.predictions = null;
      FocusScope.of(context).unfocus();
      if (mounted) setState(() {});

      print('[Search] Search completed successfully');
    } catch (error) {
      print('[Search] Error occurred: $error');

      String errorMsg;
      bool shouldShowError = false;

      if (error is GooglePlacesApiException && error.isBillingError) {
        errorMsg = 'Search is currently unavailable. Please enable billing in Google Cloud Console.';
        shouldShowError = true;
      } else if (error.toString().contains('REQUEST_DENIED') ||
          error.toString().contains('OVER_QUERY_LIMIT') ||
          error.toString().toLowerCase().contains('billing')) {
        errorMsg = 'Search is currently unavailable. Please enable billing in Google Cloud Console.';
        shouldShowError = true;
      } else {
        errorMsg = 'Search failed: ${error.toString()}';
        shouldShowError = true;
      }

      if (mounted) {
        setState(() {
          _isNearbyLoading = false;
          if (shouldShowError) {
            _showApiError = true;
            _apiErrorMessage = errorMsg;
          }
        });
      }
    }
  }

  Future<void> _routeTo(LatLng destination) async {
    if (_currentLatLng == null) return;

    _polylineCoordinates.clear();
    _polylines.clear();

    final result = await _polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: ApiKeys.googleMapsApiKey,
      request: PolylineRequest(
        origin: PointLatLng(_currentLatLng!.latitude, _currentLatLng!.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      for (final point in result.points) {
        _polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
    }

    _polylines.add(
      Polyline(
        polylineId: const PolylineId('polyline'),
        color: Colors.blue,
        width: 3,
        points: List<LatLng>.from(_polylineCoordinates),
      ),
    );

    _markers.removeWhere((m) => m.markerId.value == 'destination');
    _markers.add(
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        icon: BitmapDescriptor.defaultMarkerWithHue(90),
      ),
    );

    setState(() {});
  }

  @override
  void dispose() {
    print('[StationsPage] Disposing resources...');
    _positionSubscription?.cancel();
    _periodicRefreshTimer?.cancel();
    _searchPlaceController.dispose();
    print('[StationsPage] All resources cleaned up');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF2F4EF);
    const Color greenColor = Color(0xFF2E7D32);
    const Color lightGreen = Color(0xFFE6F2E8);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Fuel Stations",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isListView = !_isListView;
                                  });
                                },
                                child: Icon(
                                  _isListView ? Icons.map : Icons.list,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Icon(Icons.tune, color: Colors.black),
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.black54),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _searchPlaceController,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Search stations...",
                                  hintStyle: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 16,
                                  ),
                                ),
                                onChanged: (String value) {
                                  ApiServices()
                                      .getPlaces(value.toString())
                                      .then((v) {
                                    setState(() {
                                      _getPlaces = v;
                                    });
                                  });
                                },
                                onSubmitted: (value) {
                                  _searchNearbyStations(value);
                                },
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: _currentLatLng == null
                                  ? null
                                  : () {
                                      _searchNearbyStations(
                                          _searchPlaceController.text);
                                    },
                              icon: const Icon(Icons.search,
                                  color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      Visibility(
                        visible: (_searchPlaceController.text.isNotEmpty) &&
                            ((_getPlaces.predictions?.isNotEmpty ?? false)),
                        child: Container(
                          margin: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: ListView.builder(
                            itemCount: _getPlaces.predictions?.length ?? 0,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final p = _getPlaces.predictions![index];
                              return ListTile(
                                leading: const Icon(Icons.location_on),
                                title: Text(p.description.toString()),
                                onTap: () {
                                  ApiServices()
                                      .getCoordinatesFromPlaceId(
                                          p.placeId ?? '')
                                      .then((v) async {
                                    final dest = LatLng(
                                      v.result?.geometry?.location?.lat ?? 0.0,
                                      v.result?.geometry?.location?.lng ?? 0.0,
                                    );
                                    _searchPlaceController.clear();
                                    _getPlaces.predictions = null;
                                    await _routeTo(dest);
                                    _googleMapController.animateCamera(
                                      CameraUpdate.newLatLngZoom(dest, 15),
                                    );
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip("All", lightGreen, greenColor),
                            const SizedBox(width: 10),
                            _buildFilterChip("CNG", lightGreen, greenColor),
                            const SizedBox(width: 10),
                            _buildFilterChip(
                                "EV Charging", lightGreen, greenColor),
                            const SizedBox(width: 10),
                            _buildFilterChip(
                                "Open Now", lightGreen, greenColor),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _isListView ? _buildStationsListUI() : _buildMapUI(),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(String text, Color lightGreen, Color greenColor) {
    final bool selected = _selectedFilter == text;
    return GestureDetector(
      onTap: () {
        print('[Filter] User selected filter: $text');
        setState(() {
          _selectedFilter = text;
        });
        _loadNearbyStations(filter: text);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? lightGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            if (selected) Icon(Icons.check, size: 16, color: greenColor),
            if (selected) const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapUI() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: _initialPosition == null
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: _initialPosition!,
                    myLocationEnabled: true,
                    tiltGesturesEnabled: true,
                    compassEnabled: true,
                    scrollGesturesEnabled: true,
                    zoomGesturesEnabled: true,
                    onMapCreated: (controller) {
                      _googleMapController = controller;
                    },
                    markers: _markers,
                    polylines: _polylines,
                  ),
                  if (_isNearbyLoading)
                    const Positioned(
                      top: 12,
                      right: 12,
                      child: SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  if (_showApiError && _apiErrorMessage != null)
                    Positioned(
                      top: 16,
                      left: 16,
                      right: 16,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.red.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _apiErrorMessage!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                color: Colors.red,
                                onPressed: () {
                                  setState(() {
                                    _showApiError = false;
                                    _apiErrorMessage = null;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildStationsListUI() {
    final nearbyStations = _markers
        .where((m) => m.markerId.value.startsWith('nearby_'))
        .toList();

    if (_isNearbyLoading && nearbyStations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (nearbyStations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No stations found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: nearbyStations.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final marker = nearbyStations[index];
          return _buildStationCard(marker, index);
        },
      ),
    );
  }

  Widget _buildStationCard(Marker marker, int index) {
    const Color greenColor = Color(0xFF2E7D32);
    const Color lightGreen = Color(0xFFE6F2E8);

    final stationName = marker.infoWindow.title ?? 'Fuel Station';
    final stationAddress = marker.infoWindow.snippet ?? 'Address unavailable';
    
    double? distance;
    if (_currentLatLng != null) {
      distance = Geolocator.distanceBetween(
        _currentLatLng!.latitude,
        _currentLatLng!.longitude,
        marker.position.latitude,
        marker.position.longitude,
      );
    }

    final isOpen = true;
    final rating = 4.2 + (index % 3) * 0.2;

    return GestureDetector(
      onTap: () async {
        await _routeTo(marker.position);
        setState(() {
          _isListView = false;
        });
        _googleMapController.animateCamera(
          CameraUpdate.newLatLngZoom(marker.position, 16),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stationName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (distance != null)
                            Text(
                              '${(distance / 1000).toStringAsFixed(1)} km',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isOpen ? lightGreen : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isOpen ? 'Open' : 'Closed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isOpen ? greenColor : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    stationAddress,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFuelTypeChip('Petrol', greenColor, lightGreen),
                _buildFuelTypeChip('Diesel', greenColor, lightGreen),
                if (_selectedFilter == 'CNG' || _selectedFilter == 'All')
                  _buildFuelTypeChip('CNG', greenColor, lightGreen),
                if (_selectedFilter == 'EV Charging' || _selectedFilter == 'All')
                  _buildFuelTypeChip('EV', greenColor, lightGreen),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelTypeChip(String label, Color greenColor, Color lightGreen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: greenColor.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: greenColor,
        ),
      ),
    );
  }

  static Widget _marker(String text, Color greenColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: greenColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.local_gas_station, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

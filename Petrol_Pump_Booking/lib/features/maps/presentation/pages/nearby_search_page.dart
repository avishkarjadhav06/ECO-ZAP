import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart';
import 'package:petrol_pump_booking/features/maps/data/models/nearby_search_model.dart';
import 'package:petrol_pump_booking/core/utils/location_permission_handler.dart';

export 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart' show GooglePlacesApiException;

/// Builds map markers from nearby search results.
Set<Marker> buildNearbySearchMarkers(
  NearBySearchModel model, {
  String markerIdPrefix = '',
}) {
  final newMarkers = <Marker>{};
  final results = model.results ?? const [];
  for (var i = 0; i < results.length; i++) {
    final r = results[i];
    final lat = r.geometry?.location?.lat;
    final lng = r.geometry?.location?.lng;
    if (lat == null || lng == null) continue;
    newMarkers.add(
      Marker(
        markerId: MarkerId('$markerIdPrefix$i'),
        position: LatLng(lat, lng),
        icon: BitmapDescriptor.defaultMarker,
        infoWindow: InfoWindow(title: r.name ?? ''),
      ),
    );
  }
  return newMarkers;
}

/// Displays bottom sheet with nearby search results list.
Future<void> showNearbySearchBottomSheet({
  required BuildContext context,
  required NearBySearchModel nearBySearchModel,
  required GoogleMapController googleMapController,
}) async {
  final results = nearBySearchModel.results ?? const [];
  final status = nearBySearchModel.status;
  final errorMessage = nearBySearchModel.errorMessage;

  await showModalBottomSheet(
    context: context,
    builder: (context) {
      if (results.isEmpty) {
        final msg = errorMessage;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            msg != null && msg.trim().isNotEmpty
                ? msg
                : (status == null
                    ? 'No results found.'
                    : 'No results found. (status: $status)'),
          ),
        );
      }

      return ListView.separated(
        itemCount: results.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final r = results[index];
          final openNow = r.openingHours?.openNow;

          return ListTile(
            title: Text(r.name ?? ''),
            subtitle: Text(
              openNow == null ? 'Opening hours unknown' : (openNow ? 'Open' : 'Closed'),
            ),
            onTap: () {
              final lat = r.geometry?.location?.lat;
              final lng = r.geometry?.location?.lng;
              if (lat != null && lng != null) {
                googleMapController.animateCamera(
                  CameraUpdate.newLatLngZoom(LatLng(lat, lng), 16),
                );
              }
              Navigator.of(context).pop();
            },
          );
        },
      );
    },
  );
}

/// Screen for searching nearby places on Google Maps.
class NearbySearch extends StatefulWidget {
  const NearbySearch({super.key});

  @override
  State<NearbySearch> createState() => _NearbySearchState();
}

/// State for nearby search managing location-based place search.
class _NearbySearchState extends State<NearbySearch> {
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();
  late GoogleMapController googleMapController;
  Set<Marker> markers = {};

  LatLng? currentLatLng;
  bool isLoading = false;
  CameraPosition? initialPosition;
  String? apiErrorMessage;
  bool showApiError = false;

  @override
  void initState() {
    determinePosition().then((value) {
      currentLatLng = LatLng(value.latitude, value.longitude);
      initialPosition = CameraPosition(target: currentLatLng!, zoom: 15);

      setState(() {});
    });
    super.initState();
  }

  /// Builds the nearby search screen with map and search functionality.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isSearching
          ? AppBar(
              iconTheme: const IconThemeData(color: Colors.black),
              backgroundColor: Colors.greenAccent,
              centerTitle: true,
              leading: BackButton(
                color: Colors.black,
                onPressed: () {
                  setState(() {
                    isSearching = false;
                  });
                },
              ),
              title: TextField(
                controller: searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: "Search Place...",
                ),
              ),
              actions: [
                IconButton(
                    onPressed: () {
                      if (searchController.text.isNotEmpty) {
                        if (currentLatLng != null) {
                          setState(() {
                            isLoading = true;
                          });
                          ApiServices()
                              .getNearbySearch(
                                currentLatLng!.latitude,
                                currentLatLng!.longitude,
                                searchController.text.toString().trim(),
                              )
                              .then((value) {
                            print('[NearbySearchPage] Search results received');
                            print('[NearbySearchPage] Results count: ${value.results?.length ?? 0}');
                            
                            setState(() {
                              markers = buildNearbySearchMarkers(value);
                              isSearching = false;
                              isLoading = false;
                              showApiError = false;
                              apiErrorMessage = null;
                            });

                            print('[NearbySearchPage] Markers updated: ${markers.length}');

                            showNearbySearchBottomSheet(
                              context: context,
                              nearBySearchModel: value,
                              googleMapController: googleMapController,
                            );
                            searchController.clear();
                          }).onError((error, stackTrace) {
                            print('[NearbySearchPage] API Failure detected');
                            print('[NearbySearchPage] Error type: ${error.runtimeType}');
                            print('[NearbySearchPage] Billing error: ${error is GooglePlacesApiException ? error.isBillingError : false}');
                            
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
                              shouldShowError = false;
                            }

                            setState(() {
                              isLoading = false;
                              isSearching = false;
                              if (shouldShowError) {
                                showApiError = true;
                                apiErrorMessage = errorMsg;
                              }
                            });

                            if (!shouldShowError) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(errorMsg),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          });
                        }
                      } else {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content: Text("Please Enter Place Name"),
                          backgroundColor: Colors.redAccent,
                        ));
                      }
                    },
                    icon: isLoading
                        ? const CircularProgressIndicator()
                        : const CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.search)))
              ],
            )
          : AppBar(
              centerTitle: true,
              backgroundColor: Colors.greenAccent,
              title: const Text("Search Nearby"),
              actions: [
                IconButton(
                    onPressed: () {
                      setState(() {
                        isSearching = true;
                      });
                    },
                    icon: const Icon(Icons.search))
              ],
            ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            initialPosition == null
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : GoogleMap(
                  initialCameraPosition: initialPosition!,
                  myLocationEnabled: true,
                  tiltGesturesEnabled: true,
                  compassEnabled: true,
                  scrollGesturesEnabled: true,
                  zoomGesturesEnabled: true,
                  onMapCreated: (GoogleMapController controller) {
                    googleMapController = controller;
                  },
                  markers: markers,
                ),
            if (showApiError && apiErrorMessage != null)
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
                            apiErrorMessage!,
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
                              showApiError = false;
                              apiErrorMessage = null;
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
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.my_location_rounded),
        onPressed: () {
          googleMapController
              .animateCamera(CameraUpdate.newLatLngZoom(currentLatLng!, 16));
        },
      ),
    );
  }

}



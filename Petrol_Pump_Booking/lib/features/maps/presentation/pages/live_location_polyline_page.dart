import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart';
import 'package:petrol_pump_booking/features/maps/data/models/get_places.dart';
import 'package:petrol_pump_booking/core/config/api_keys.dart';
import 'package:petrol_pump_booking/features/maps/utils/marker_icon.dart';

/// Screen displaying live location tracking with polyline route.
class LiveLocationPolyline extends StatefulWidget {
  const LiveLocationPolyline({super.key});

  @override
  State<LiveLocationPolyline> createState() => _LiveLocationPolylineState();
}

/// State for live location polyline managing real-time location updates and route display.
class _LiveLocationPolylineState extends State<LiveLocationPolyline> {
  late GoogleMapController googleMapController;

  bool isSearching = false;
  TextEditingController searchController = TextEditingController();

  CameraPosition? initialPosition;

  Set<Marker> markers = {};
  Set<Polyline> polyline = {};

  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  LatLng? originLatLng;
  LatLng? destinationLatLng;

  BitmapDescriptor? liveLocationMarker;

  @override
  void initState() {
    _determinePosition();
    super.initState();
  }

  GetPlaces getPlaces = GetPlaces();
  String distance = "";
  String destinationAddress = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isSearching
          ? AppBar(
              backgroundColor: Colors.greenAccent,
              centerTitle: true,
              leading: BackButton(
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
                onChanged: (String value) {
                  print(value.toString());
                  ApiServices().getPlaces(value.toString()).then((value) {
                    setState(() {
                      getPlaces = value;
                    });
                  });
                },
              ),
            )
          : AppBar(
              centerTitle: true,
              backgroundColor: Colors.greenAccent,
              title: const Text("Live Location Polyline"),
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
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => FocusScope.of(context).unfocus(),
        child: initialPosition == null
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: initialPosition!,
                    tiltGesturesEnabled: true,
                    compassEnabled: true,
                    scrollGesturesEnabled: true,
                    zoomGesturesEnabled: true,
                    onMapCreated: (GoogleMapController controller) {
                      googleMapController = controller;
                    },
                    markers: markers,
                    polylines: polyline,
                  ),
                  Visibility(
                    visible: getPlaces.predictions == null ? false : true,
                    child: Container(
                      color: Colors.white,
                      child: ListView.builder(
                          itemCount: getPlaces.predictions?.length ?? 0,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return ListTile(
                              onTap: () {
                                ApiServices()
                                    .getCoordinatesFromPlaceId(
                                        getPlaces.predictions?[index].placeId ??
                                            "")
                                    .then((value) {
                                  polylineCoordinates.clear();
                                  searchController.clear();
                                  markers.removeWhere((element) =>
                                      element.mapsId.value
                                          .compareTo('destination') ==
                                      0);

                                  destinationLatLng = LatLng(
                                      value.result?.geometry?.location?.lat ??
                                          0.0,
                                      value.result?.geometry?.location?.lng ??
                                          0.0);
                                  getPlaces.predictions = null;
                                  isSearching = false;

                                  print("demo LatLng ${destinationLatLng}");

                                  markers.add(Marker(
                                      markerId: const MarkerId('destination'),
                                      position: destinationLatLng!,
                                      icon: BitmapDescriptor.defaultMarker));

                                  _getPolyline();

                                  setState(() {});
                                }).onError((error, stackTrace) {
                                  print(error.toString());
                                });
                              },
                              leading: const Icon(Icons.location_on),
                              title: Text(getPlaces
                                  .predictions![index].description
                                  .toString()),
                            );
                          }),
                    ),
                  ),
                ],
              ),
      ),
      bottomSheet: distance == ""
          ? const SizedBox()
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Distance: $distance",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    "Destination Address: $destinationAddress",
                    style: const TextStyle(
                        fontWeight: FontWeight.w400, fontSize: 18),
                  )
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.my_location_outlined),
          onPressed: () {
            googleMapController
                .animateCamera(CameraUpdate.newLatLngZoom(originLatLng!, 17));
          }),
    );
  }

  _getPolyline() async {
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: ApiKeys.googleMapsApiKey,
      request: PolylineRequest(
        origin: PointLatLng(originLatLng!.latitude, originLatLng!.longitude),
        destination: PointLatLng(destinationLatLng!.latitude, destinationLatLng!.longitude),
        mode: TravelMode.driving,
      ),
    );

    polylineCoordinates.clear();

    if (result.points.isNotEmpty) {
      result.points.forEach((PointLatLng point) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      });
    }

    // Calculate distance manually using Geolocator since result.distance is deprecated
    double calculatedDistance = Geolocator.distanceBetween(
      originLatLng!.latitude,
      originLatLng!.longitude,
      destinationLatLng!.latitude,
      destinationLatLng!.longitude,
    );
    
    // Convert meters to kilometers and format
    distance = "${(calculatedDistance / 1000).toStringAsFixed(2)} km";
    
    // Set destination address (you can integrate with geocoding service if needed)
    destinationAddress = "${destinationLatLng!.latitude.toStringAsFixed(4)}, ${destinationLatLng!.longitude.toStringAsFixed(4)}";

    polyline.add(Polyline(
      polylineId: const PolylineId('polyline'),
      color: Colors.blue,
      width: 8,
      points: polylineCoordinates,
    ));

    googleMapController
        .animateCamera(CameraUpdate.newLatLngZoom(originLatLng!, 17));
    setState(() {});
  }

  final GeolocatorPlatform _geolocatorPlatform = GeolocatorPlatform.instance;

  _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await _geolocatorPlatform.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await _geolocatorPlatform.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocatorPlatform.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    late LocationSettings locationSettings;

    if (defaultTargetPlatform == TargetPlatform.android) {
      locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 4,
        forceLocationManager: true,
        intervalDuration: const Duration(seconds: 10),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      locationSettings = AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.fitness,
        distanceFilter: 4,
        pauseLocationUpdatesAutomatically: true,
        // Only set to true if our app will be started up in the background.
        showBackgroundLocationIndicator: false,
      );
    } else {
      locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      );
    }

    await getBytesFromAsset("assets/live_location_icon.png", 150).then((value) {
      setState(() {
        liveLocationMarker = value;
      });
    });

    _geolocatorPlatform
        .getPositionStream(locationSettings: locationSettings)
        .listen((Position? position) {
      print(position == null
          ? 'Unknown'
          : '${position.latitude.toString()}, ${position.longitude.toString()}');

      originLatLng = LatLng(position!.latitude, position.longitude);
      // originLatLng = const LatLng(30.7046486, 76.71787259999999);

      initialPosition = CameraPosition(target: originLatLng!, zoom: 15);

      markers.removeWhere(
          (element) => element.mapsId.value.compareTo('origin') == 0);
      markers.add(Marker(
          markerId: const MarkerId('origin'),
          position: originLatLng!,
          icon: liveLocationMarker!));

      if (destinationLatLng != null) {
        _getPolyline();
      }
      setState(() {});
    });
  }
}

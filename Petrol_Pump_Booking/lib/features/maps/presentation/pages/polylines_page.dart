import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_booking/core/config/api_keys.dart';

/// Screen displaying route with polyline between two locations.
class PolylineScreen extends StatefulWidget {
  final LatLng originPosition, destinationPosition;
  const PolylineScreen({super.key, required this.originPosition, required this.destinationPosition});

  @override
  State<PolylineScreen> createState() => _PolylineScreenState();
}

/// State for polyline screen managing route rendering and distance calculation.
class _PolylineScreenState extends State<PolylineScreen> {

  Completer<GoogleMapController> googleMapController = Completer();

  Set<Marker> markers = {};
  Set<Polyline> polyline = {};

  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  String distance = "";

  bool isLoading = true;


  @override
  void initState() {
   markers.add(
     Marker(markerId: const MarkerId('origin'),
     position: widget.originPosition,
     icon: BitmapDescriptor.defaultMarker
     )
   );

   markers.add(
       Marker(markerId: const MarkerId('destination'),
           position: widget.destinationPosition,
           icon: BitmapDescriptor.defaultMarkerWithHue(90)
       )
   );

   _getPolyline ();

    super.initState();
  }

  /// Builds the map screen with polyline route.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.greenAccent,
        title: Text(distance),
      ),

        body: isLoading? const Center(child: CircularProgressIndicator(),):
        GoogleMap(
          initialCameraPosition: CameraPosition(
              target: LatLng(widget.originPosition.latitude, widget.originPosition.longitude), zoom: 15),
          myLocationEnabled: true,
          tiltGesturesEnabled: true,
          compassEnabled: true,
          scrollGesturesEnabled: true,
          zoomGesturesEnabled: true,
          onMapCreated: (GoogleMapController controller){
            googleMapController.complete(controller);
          },
          markers: markers,
          polylines: polyline,
        )
    );
  }

  /// Fetches and renders polyline route between origin and destination.
  _getPolyline() async {
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: ApiKeys.googleMapsApiKey,
      request: PolylineRequest(
        origin: PointLatLng(widget.originPosition.latitude, widget.originPosition.longitude),
        destination: PointLatLng(widget.destinationPosition.latitude, widget.destinationPosition.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      for (PointLatLng point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
    }

    // Calculate distance manually since result.distance is deprecated
    double calculatedDistance = _calculateTotalDistance(polylineCoordinates);
    distance = "${calculatedDistance.toStringAsFixed(2)} km";

    polyline.add(
      Polyline(
        polylineId: const PolylineId('polyline'),
        color: Colors.blue,
        width: 3,
        points: polylineCoordinates,
      )
    );

    isLoading = false;
    setState(() {});
  }

  /// Calculates total distance along the polyline route.
  double _calculateTotalDistance(List<LatLng> coordinates) {
    double totalDistance = 0.0;
    for (int i = 0; i < coordinates.length - 1; i++) {
      totalDistance += _coordinateDistance(
        coordinates[i].latitude,
        coordinates[i].longitude,
        coordinates[i + 1].latitude,
        coordinates[i + 1].longitude,
      );
    }
    return totalDistance;
  }

  /// Calculates distance between two coordinates using Haversine formula.
  /// Returns distance in kilometers.
  double _coordinateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    double distance = earthRadius * c;

    return distance;
  }

  /// Converts degrees to radians.
  double _toRadians(double degrees) {
    return degrees * pi / 180;
  }
}

import 'dart:convert';
import 'package:petrol_pump_booking/features/maps/data/models/get_coordinates_from_place_id.dart';
import 'package:petrol_pump_booking/features/maps/data/models/get_places.dart';
import 'package:petrol_pump_booking/features/maps/data/models/nearby_search_model.dart';
import 'package:http/http.dart' as http;
import 'package:petrol_pump_booking/core/config/api_keys.dart';
import 'package:petrol_pump_booking/features/maps/data/models/place_from_coordinates.dart';

class GooglePlacesApiException implements Exception {
  final String status;
  final String? errorMessage;
  final bool isBillingError;

  GooglePlacesApiException({
    required this.status,
    this.errorMessage,
    required this.isBillingError,
  });

  @override
  String toString() {
    return errorMessage ?? 'Google Places API error: $status';
  }
}

/// Service class for Google Maps and Places API calls.
class ApiServices {
  /// Validates that the API key is configured before making API calls.
  void _requireApiKey() {
    if (ApiKeys.googleMapsApiKey.isEmpty || ApiKeys.googleMapsApiKey == "YOUR_GOOGLE_MAPS_API_KEY") {
      throw StateError(
        'Missing Google Maps API key. Please configure the API key in ApiKeys.',
      );
    }
  }

  /// Fetches place details from latitude and longitude coordinates.
  Future<PlaceFromCoordinates> placeFromCoordinates(
      double lat, double lng) async {
    _requireApiKey();
    Uri url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=${ApiKeys.googleMapsApiKey}');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return PlaceFromCoordinates.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('API ERROR: placeFromCoordinates');
    }
  }

  /// Searches for places using autocomplete API based on input text.
  Future<GetPlaces> getPlaces(String placeName) async {
    _requireApiKey();
    Uri url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$placeName&key=${ApiKeys.googleMapsApiKey}');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return GetPlaces.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('API ERROR: getPlaces');
    }
  }

  /// Retrieves coordinates and details for a specific place ID.
  Future<GetCoordinatesFromPlaceId> getCoordinatesFromPlaceId(
      String placeId) async {
    _requireApiKey();
    Uri url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?placeid=$placeId&key=${ApiKeys.googleMapsApiKey}');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return GetCoordinatesFromPlaceId.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('API ERROR: getPlaces');
    }
  }

  /// Searches for nearby places based on location and keyword.
  Future<NearBySearchModel> getNearbySearch(
      double lat, double lng, String text, {bool? openNow}) async {
    _requireApiKey();

    final Map<String, String> params = {
      'location': '$lat,$lng',
      'radius': '1000',
      'keyword': text,
      'key': ApiKeys.googleMapsApiKey,
    };

    if (openNow != null) {
      params['opennow'] = openNow.toString();
    }

    final Uri url = Uri.https(
        'maps.googleapis.com', '/maps/api/place/nearbysearch/json', params);

    print('[API REQUEST] URL: $url');
    print('[API REQUEST] Location: $lat,$lng | Keyword: $text | OpenNow: ${openNow ?? "not set"}');

    try {
      final response = await http.get(url);

      print('[API RESPONSE] Status Code: ${response.statusCode}');
      print('[API RESPONSE] Raw Body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final googleStatus = json['status'];
        final errorMessage = json['error_message'];
        final resultsCount = json['results']?.length ?? 0;

        print('[API RESPONSE] Google Status: $googleStatus');
        print('[API RESPONSE] Error Message: ${errorMessage ?? "none"}');
        print('[API RESPONSE] Results Count: $resultsCount');

        final model = NearBySearchModel.fromJson(json);

        if (model.status != null && model.status != 'OK') {
          final status = model.status!;
          final isBillingError = status == 'REQUEST_DENIED' ||
              status == 'OVER_QUERY_LIMIT' ||
              (model.errorMessage?.toLowerCase().contains('billing') ?? false);

          print('[API ERROR] Google API returned error status: $status');
          print('[API ERROR] Is Billing Error: $isBillingError');

          throw GooglePlacesApiException(
            status: status,
            errorMessage: model.errorMessage,
            isBillingError: isBillingError,
          );
        }

        print('[API SUCCESS] Nearby search completed successfully');
        return model;
      }

      print('[API ERROR] HTTP Error - Status Code: ${response.statusCode}');
      throw Exception('API ERROR: getNearbySearch (http ${response.statusCode})');
    } catch (error) {
      print('[API ERROR] Exception Type: ${error.runtimeType}');
      print('[API ERROR] Exception Message: $error');
      rethrow;
    }
  }
}

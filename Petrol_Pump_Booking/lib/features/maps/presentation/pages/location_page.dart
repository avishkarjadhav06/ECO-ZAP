import 'package:flutter/material.dart';
import 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart';
import 'package:petrol_pump_booking/features/maps/data/models/get_places.dart';
import 'package:petrol_pump_booking/core/utils/location_permission_handler.dart';
import 'package:petrol_pump_booking/features/maps/presentation/pages/google_maps_page.dart';

/// Screen for searching locations and accessing current location.
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

/// State for location screen managing place search and selection.
class _LocationScreenState extends State<LocationScreen> {
  TextEditingController searchPlaceController = TextEditingController();
  GetPlaces getPlaces = GetPlaces();
  
  /// Builds the location search screen with autocomplete.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.greenAccent,
        title: const Text('Location'),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
          child: Column(
            children: [
              TextField(
                controller: searchPlaceController,
              decoration: const InputDecoration(hintText: "Search Place..."),
              onChanged: (String value) {
                print(value.toString());
                ApiServices().getPlaces(value.toString()).then((value) {
                  setState(() {
                    getPlaces = value;
                  });
                });
              },
            ),
            Visibility(
              visible: searchPlaceController.text.isEmpty ? false : true,
              child: Expanded(
                child: ListView.builder(
                    itemCount: getPlaces.predictions?.length ?? 0,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return ListTile(
                        onTap: () {
                          print(
                              'PlaceId: ${getPlaces.predictions?[index].placeId}');
                          ApiServices()
                              .getCoordinatesFromPlaceId(
                                  getPlaces.predictions?[index].placeId ?? "")
                              .then((value) {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => GoogleMapsScreen(
                                        lat: value.result?.geometry?.location
                                                ?.lat ??
                                            0.0,
                                        lng: value.result?.geometry?.location
                                                ?.lng ??
                                            0.0)));
                          }).onError((error, stackTrace) {
                            print('Error: ${error.toString()}');
                          });
                        },
                        leading: const Icon(Icons.location_on),
                        title: Text(getPlaces.predictions![index].description
                            .toString()),
                      );
                    }),
              ),
            ),
            Visibility(
              visible: searchPlaceController.text.isEmpty ? true : false,
              child: Container(
                margin: const EdgeInsets.only(top: 20),
                child: ElevatedButton(
                    onPressed: () {
                      determinePosition().then((value) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => GoogleMapsScreen(
                                    lat: value.latitude,
                                    lng: value.longitude)));
                      }).onError((error, stackTrace) {
                        print('LOCATION ERROR: ${error.toString()}');
                      });
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.my_location,
                          color: Colors.green,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        Text('Current location')
                      ],
                    )),
              ),
            )
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_booking/features/maps/data/services/google_maps_service.dart';
import 'package:petrol_pump_booking/features/maps/data/models/get_places.dart';
import 'package:petrol_pump_booking/features/maps/presentation/pages/polylines_page.dart';
import 'package:petrol_pump_booking/core/utils/location_permission_handler.dart';

/// Screen for searching origin and destination locations for route planning.
class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});

  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

/// State for search location screen managing dual location search.
class _SearchLocationScreenState extends State<SearchLocationScreen> {
  TextEditingController originController = TextEditingController();
  TextEditingController destinationController = TextEditingController();

  LatLng? originLatLng;
  LatLng? destinationLatLng;

  bool isSearching = false;
  bool isFocusOnOrigin = true;

  GetPlaces getPlaces = GetPlaces();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.greenAccent,
        title: const Text('Search Location'),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: originController,
                      decoration:
                          const InputDecoration(hintText: "Search Place.."),
                      onChanged: (String value) {
                        print(value.toString());
                        ApiServices().getPlaces(value.toString()).then((value) {
                          setState(() {
                            getPlaces = value;
                          });
                        });
                      },
                      onTap: () {
                        setState(() {
                          isFocusOnOrigin = true;
                        });
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 15,
                  ),
                  const Text(
                    'Or',
                    style: TextStyle(fontSize: 20),
                  ),
                  const SizedBox(
                    width: 15,
                  ),
                  SizedBox(
                    height: 45,
                    width: 150,
                    child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isSearching = true;
                          });
                          determinePosition().then((value) {
                            ApiServices()
                                .placeFromCoordinates(
                                    value.latitude, value.longitude)
                                .then((value) {
                              originController.text =
                                  value.results![0].formattedAddress.toString();
                              originLatLng = LatLng(
                                  value.results![0].geometry?.location?.lat ??
                                      0.0,
                                  value.results![0].geometry?.location?.lng ??
                                      0.0);
                              isSearching = false;
                              setState(() {});
                            });
                          });
                        },
                        child: isSearching
                            ? const CircularProgressIndicator()
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.my_location_sharp),
                                  Text('Current')
                                ],
                              )),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              const Text(
                'To',
                style: TextStyle(fontSize: 20),
              ),
              TextFormField(
                controller: destinationController,
                decoration: const InputDecoration(hintText: "Search Place.."),
                onChanged: (String value) {
                  print(value.toString());
                  ApiServices().getPlaces(value.toString()).then((value) {
                    setState(() {
                      getPlaces = value;
                    });
                  });
                },
                onTap: () {
                  setState(() {
                    isFocusOnOrigin = false;
                  });
                },
              ),
              const SizedBox(
                height: 20,
              ),
              Visibility(
                visible: getPlaces.predictions == null ? false : true,
                child: Expanded(
                  child: ListView.builder(
                      itemCount: getPlaces.predictions?.length ?? 0,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return ListTile(
                          onTap: () {
                            ApiServices()
                                .getCoordinatesFromPlaceId(
                                    getPlaces.predictions?[index].placeId ?? "")
                                .then((value) {
                              if (isFocusOnOrigin) {
                                originLatLng = LatLng(
                                    value.result?.geometry?.location?.lat ??
                                        0.0,
                                    value.result?.geometry?.location?.lng ??
                                        0.0);
                                originController.text =
                                    value.result?.formattedAddress ?? "";
                                getPlaces.predictions = null;
                              } else {
                                destinationController.text =
                                    value.result?.formattedAddress ?? "";
                                destinationLatLng = LatLng(
                                    value.result?.geometry?.location?.lat ??
                                        0.0,
                                    value.result?.geometry?.location?.lng ??
                                        0.0);
                                getPlaces.predictions = null;
                              }
                              setState(() {});
                            }).onError((error, stackTrace) {
                              print(error.toString());
                            });
                          },
                          leading: const Icon(Icons.location_on),
                          title: Text(getPlaces.predictions![index].description
                              .toString()),
                        );
                      }),
                ),
              ),
              SizedBox(
                height: 45,
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () {
                      if (originLatLng == null || destinationLatLng == null) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content: Text("Please Enter Places"),
                          backgroundColor: Colors.redAccent,
                        ));
                      } else {
                        print(
                            '${originLatLng.toString()} | ${destinationLatLng.toString()}');
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PolylineScreen(
                                      originPosition: originLatLng!,
                                      destinationPosition: destinationLatLng!,
                                    )));
                      }
                    },
                    child: const Text('Submit')),
              )
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:ffi';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:app_settings/app_settings.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:directapp/Model/MapModel.dart';
import 'package:directapp/UI/HomePage.dart';
import 'package:directapp/UI/ProviderDetailsPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/EditingDrugsPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ServicePage/EditingServicesPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CircleWidget.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:directapp/UTILs/constant.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:directapp/googlesearch/search_map_place.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:http/http.dart' as http;

class ChooseServicesProviderFromMap extends StatefulWidget {
  ChooseServicesProviderFromMap(
      {Key? key, this.type, this.lat, this.long, this.claimId, this.items})
      : super(key: key);
  final String? type;
  final double? lat;
  final double? long;
  final String? claimId;
  final List<DataServices>? items;

  @override
  State<ChooseServicesProviderFromMap> createState() =>
      ChooseServicesProviderFromMapState();
}

class ChooseServicesProviderFromMapState
    extends State<ChooseServicesProviderFromMap> with TickerProviderStateMixin {
  CameraPosition? _Location;

  String serviceId = "&sprovider_category_id=3";
  List<Categories> providersCategoryList = [];
  int _current = 0;
  List<ProvidersFromTypeModelAPI>? providersList;
  bool cameraMoved = false; // No nullability needed

  LatLng? userLatLang = LatLng(30.033333, 31.233334);
  Set<Marker> markers = {};
  Completer<GoogleMapController> _controller = Completer();
  LatLng? currentCameraPosition;
  bool? loading;
  bool? loadingProvider;
  String openGPS = "";
  bool? noProviders;
  @override
  void dispose() {
    // TODO: implement dispose

    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    providersList = [];
    loading = true;
    loadingProvider = true;
    noProviders = false;

    isLocationOpen().then((value) {
      if (value == false) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("${tr('open_gps')}")));
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: new Text("${tr('open_gps')}"),
              actions: <Widget>[
                TextButton(
                    onPressed: () {
                      AppSettings.openAppSettings(
                          type: AppSettingsType.location);
                      Navigator.pop(context);
                    },
                    child: Text("${tr('confirm')}")),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: Text("${tr('cancel')}"))
              ],
            );
          },
        );
      } else {}
    });

    getCurrentLocation().then((position) {
      print("This is Position : $position");
      getProvidersFromServicesOnMapPage(context, widget.type!, widget.items!,
              position.longitude, position.latitude)
          .then((response) {
        print("this is in init gerProviders");
        setState(() {
          if (response.providers!.length == 0) {
            noProviders = true;
          } else {
            noProviders = false;
            providersList!.add(response);
            loadingProvider = false;

            userLatLang = LatLng(
                double.parse(providersList![0].providers![0].lat!.trim()),
                double.parse(providersList![0].providers![0].lang!.trim()));
            _Location = CameraPosition(
              target: LatLng(
                  double.parse(providersList![0].providers![0].lat!.trim()),
                  double.parse(providersList![0].providers![0].lang!.trim())),
              zoom: 13.4746,
            );
            fetchProviders(serviceId);
          }
        });
      });
      cameraMoved = false;
    });
    super.initState();
  }

  CameraPosition _initialLocation = CameraPosition(
    target: LatLng(30.033333, 31.233334), // Coordinates for Cairo
    zoom: 13.0, // Adjust the zoom level as needed
  );

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: Text(tr('choose_your_provider')),
          backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
        ),
        body: ClipRRect(
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(25), topLeft: Radius.circular(25)),
          child: Stack(
            children: [
              Container(
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(245, 245, 245, 1.0),
                  ),
                  child: mapWidget()),
              Positioned(
                top: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: allowCameraMoved(),
                  // SearchMapPlaceWidget(
                  //   apiKey: "${Constant.GOOGLE_MAPS_APIS_KEY}",
                  //   language: 'ar',
                  //   placeholder: "${tr('search')}",
                  //   iconColor: Colors.red,
                  //   onSelected: (Place place) async {
                  //     final geolocation = await place.geolocation;
                  //     FocusScope.of(context).requestFocus(new FocusNode());
                  //
                  //     setState(() {
                  //       loadingProvider = true;
                  //       loading = true;
                  //       markers.clear();
                  //       providersList!.clear();
                  //       userLatLang = geolocation.coordinates;
                  //       getProvidersFromServicesOnMapPage(
                  //               context,
                  //               widget.type!,
                  //               widget.items!,
                  //               userLatLang!.longitude,
                  //               userLatLang!.latitude)
                  //           .then((response) {
                  //         setState(() {
                  //           if (response.providers!.length == 0) {
                  //             noProviders = true;
                  //             loadingProvider = false;
                  //             loading = false;
                  //           } else {
                  //             noProviders = false;
                  //             providersList!.add(response);
                  //             loadingProvider = false;
                  //
                  //             userLatLang = LatLng(
                  //                 double.parse(
                  //                     providersList![0].providers![0].lat!),
                  //                 double.parse(
                  //                     providersList![0].providers![0].lang!));
                  //             _Location = CameraPosition(
                  //               target: LatLng(
                  //                   double.parse(
                  //                       providersList![0].providers![0].lat!),
                  //                   double.parse(
                  //                       providersList![0].providers![0].lang!)),
                  //               zoom: 13.4746,
                  //             );
                  //             fetchProviders(serviceId);
                  //           }
                  //         });
                  //       });
                  //     });
                  //
                  //     final GoogleMapController controller =
                  //         await _controller.future;
                  //     final CameraPosition _userLocation =
                  //         CameraPosition(target: userLatLang!, zoom: 13.4746);
                  //     controller.animateCamera(
                  //         CameraUpdate.newCameraPosition(_userLocation));
                  //   },
                  // ),
                ),
              ),
            ],
          ),
        ));
  }

  Widget mapWidget() {
    if (_Location != null) {
      // Add user marker
      markers.add(
        Marker(
          markerId: const MarkerId("user_marker"),
          visible: true,
          position: userLatLang!,
          icon: cameraMoved
              ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue)
              : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          zIndex: 1,
          draggable: false,
          alpha: cameraMoved == true ? 0.0 : 1.0,
          onDragEnd: (position) {
            setState(() {
              print("This is Drag End : $userLatLang");
              userLatLang = LatLng(position.latitude, position.longitude);
              fetchProviders(serviceId);
            });
          },
        ),
      );

      return Stack(
        children: <Widget>[
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _Location!,
            markers: markers,
            zoomGesturesEnabled: true,
            mapToolbarEnabled: false,
            onCameraMove: (CameraPosition position) {
              if (cameraMoved!) {
                setState(() {
                  currentCameraPosition = position.target;
                  userLatLang = position.target;
                });
              }
            },
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
            circles: cameraMoved!
                ? Set.of([Circle(circleId: const CircleId("camera_circle"))])
                : Set.of([
                    Circle(
                      circleId: const CircleId("user_circle"),
                      radius: 5000,
                      visible: true,
                      fillColor: const Color.fromRGBO(240, 3, 20, 1.0)
                          .withOpacity(0.1),
                      strokeWidth: 1,
                      strokeColor: const Color.fromRGBO(240, 3, 20, 1.0),
                      center: userLatLang!,
                    ),
                  ]),
          ),
          if (cameraMoved!)
            Center(
              child: Image.asset('assets/pin.png'),
            ),
          Positioned(
            bottom: 25,
            right: 0,
            left: 0,
            child: loadingProvider!
                ? Container(
                    width: 100,
                    height: 100,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : CarouselSlider(
                    options: CarouselOptions(
                      height: MediaQuery.of(context).size.height / 5,
                      initialPage: _current,
                      scrollPhysics: BouncingScrollPhysics(),
                      enlargeCenterPage: true,
                      autoPlay: false,
                      reverse: true,
                      enableInfiniteScroll: false,
                      aspectRatio: 15.0,
                      scrollDirection: Axis.horizontal,
                      onPageChanged: (index, reason) async {
                        setState(() {
                          _current = index;
                          final selectedProvider =
                              providersList![0].providers![_current];
                          _Location = CameraPosition(
                            target: LatLng(
                              double.parse(
                                selectedProvider.lat!.replaceAll(',', ''),
                              ),
                              double.parse(
                                selectedProvider.lang!.replaceAll(',', ''),
                              ),
                            ),
                            zoom: 18.4746,
                          );
                        });
                        final GoogleMapController controller =
                            await _controller.future;
                        controller.animateCamera(
                            CameraUpdate.newCameraPosition(_Location!));
                      },
                    ),
                    items: providersList![0].providers!.map((provider) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height / 4.5,
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditingServicesPage(
                                      items: widget.items!,
                                      claimId: widget.claimId,
                                      type: widget.type!,
                                      userLocation: userLatLang!,
                                      providerId: provider.id.toString(),
                                    ),
                                  ),
                                );
                              },
                              child: providerFromMapCardWidget(
                                context,
                                provider,
                                widget,
                                "$DOMAIN_URL/fontawsomepng/flask_64_64.png",
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
          ),
          if (loading!)
            Positioned(
              top: 180,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      );
    } else {
      return Stack(
        children: <Widget>[
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _initialLocation,
            markers: markers,
            zoomGesturesEnabled: true,
            mapToolbarEnabled: false,
            onCameraMove: (CameraPosition position) {
              if (cameraMoved) {
                setState(() {
                  currentCameraPosition = position.target;
                  userLatLang = position.target;
                });
              }
            },
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
            circles: cameraMoved
                ? Set.of([Circle(circleId: const CircleId("camera_circle"))])
                : Set.of([
                    Circle(
                      circleId: const CircleId("user_circle"),
                      radius: 5000,
                      visible: true,
                      fillColor: const Color.fromRGBO(240, 3, 20, 1.0)
                          .withOpacity(0.1),
                      strokeWidth: 1,
                      strokeColor: const Color.fromRGBO(240, 3, 20, 1.0),
                      center: userLatLang!,
                    ),
                  ]),
          ),
          if (cameraMoved)
            Center(
              child: Image.asset('assets/pin.png'),
            ),
          Positioned(
            bottom: 25,
            right: 0,
            left: 0,
            child: noProviders!
                ? Card(
                    child: Container(
                      padding: EdgeInsets.all(15),
                      child: Center(
                        child: Text("${tr('no_providers')}"),
                      ),
                    ),
                    margin: EdgeInsets.all(20),
                  )
                : loadingProvider!
                    ? Container(
                        width: 100,
                        height: 100,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : CarouselSlider(
                        options: CarouselOptions(
                          height: MediaQuery.of(context).size.height / 5,
                          initialPage: _current,
                          scrollPhysics: BouncingScrollPhysics(),
                          enlargeCenterPage: true,
                          autoPlay: false,
                          reverse: true,
                          enableInfiniteScroll: false,
                          aspectRatio: 15.0,
                          scrollDirection: Axis.horizontal,
                          onPageChanged: (index, reason) async {
                            setState(() {
                              _current = index;
                              final selectedProvider =
                                  providersList![0].providers![_current];
                              _Location = CameraPosition(
                                target: LatLng(
                                  double.parse(
                                    selectedProvider.lat!.replaceAll(',', ''),
                                  ),
                                  double.parse(
                                    selectedProvider.lang!.replaceAll(',', ''),
                                  ),
                                ),
                                zoom: 18.4746,
                              );
                            });
                            final GoogleMapController controller =
                                await _controller.future;
                            controller.animateCamera(
                                CameraUpdate.newCameraPosition(_Location!));
                          },
                        ),
                        items: providersList![0].providers!.map((provider) {
                          return Builder(
                            builder: (BuildContext context) {
                              return Container(
                                width: MediaQuery.of(context).size.width,
                                height:
                                    MediaQuery.of(context).size.height / 4.5,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EditingServicesPage(
                                          items: widget.items!,
                                          claimId: widget.claimId,
                                          type: widget.type!,
                                          userLocation: userLatLang!,
                                          providerId: provider.id.toString(),
                                        ),
                                      ),
                                    );
                                  },
                                  child: providerFromMapCardWidget(
                                    context,
                                    provider,
                                    widget,
                                    "$DOMAIN_URL/fontawsomepng/flask_64_64.png",
                                  ),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
          ),
          if (loading!)
            Positioned(
              top: 180,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      );
    }
  }

  Widget allowCameraMoved() {
    return Container(
      child: cameraMoved == true
          ? FloatingActionButton.extended(
              label: Container(
                width: MediaQuery.of(context).size.width / 1.2,
                height: MediaQuery.of(context).size.height / 14,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  gradient: new LinearGradient(
                      colors: [
                        Color.fromRGBO(240, 3, 20, 0.5),
                        Colors.redAccent[200]!
                      ],
                      begin: const FractionalOffset(0.5, 0.0),
                      end: const FractionalOffset(0.0, 0.9),
                      stops: [0.0, 1.0],
                      tileMode: TileMode.clamp),
                ),
                child: Icon(
                  Icons.done,
                  size: 35,
                  color: Colors.white,
                ),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              onPressed: () {
                setState(() {
                  if (cameraMoved == true) {
                    getProvidersFromServicesOnMapPage(
                            context,
                            widget.type!,
                            widget.items!,
                            currentCameraPosition!.longitude,
                            currentCameraPosition!.latitude)
                        .then((response) {
                      print("this is in allow camera move gerProviders");
                      setState(() {
                        if (response.providers!.length == 0) {
                          noProviders = true;
                        } else {
                          noProviders = false;
                          providersList!.clear(); // Clear previous providers
                          providersList!.add(response);
                          _current = 0; // Reset carousel index
                          loadingProvider = false;
                          userLatLang = currentCameraPosition;
                          _Location = CameraPosition(
                            target: userLatLang!,
                            zoom: 13.4746,
                          );
                          fetchProviders(serviceId);
                        }
                      });
                    });
                  }
                  cameraMoved = false;
                });
              },
              tooltip: "تأكيد الموقع",
              heroTag: "pin",
            )
          : FloatingActionButton.extended(
              label: Container(
                width: MediaQuery.of(context).size.width / 1.2,
                height: MediaQuery.of(context).size.height / 14,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  gradient: new LinearGradient(
                      colors: [
                        Color.fromRGBO(240, 3, 20, 0.5),
                        Colors.redAccent[200]!
                      ],
                      begin: const FractionalOffset(0.5, 0.0),
                      end: const FractionalOffset(0.0, 0.9),
                      stops: [0.0, 1.0],
                      tileMode: TileMode.clamp),
                ),
                child: Icon(
                  Icons.edit_location,
                  size: 30,
                  color: Colors.white,
                ),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              onPressed: () {
                setState(() {
                  cameraMoved = true;
                  markers.clear();
                });
              },
              tooltip: "التحريك علي الخريطة",
              heroTag: "pin",
            ),
    );
  }

  //@TODO fetching nearby Providers
  Future<void> fetchProviders(String serviceId) async {
    setState(() {
      loading = true;
      markers.clear(); // Clear old markers
    });
    print(
        "Fetching providers at new camera position: ${currentCameraPosition?.latitude}, ${currentCameraPosition?.longitude}");

    if (providersList == null ||
        providersList!.isEmpty ||
        providersList![0].providers!.isEmpty) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("${tr('no_providers')}")));
      return;
    }
      for (var provider in providersList![0].providers!) {
        final providerLat = double.parse(provider.lat!.replaceAll(',', ''));
        final providerLng = double.parse(provider.lang!.replaceAll(',', ''));


        convertPngToMapMarker("$DOMAIN_URL/fontawsomepng/flask_64_64.png")
            .then((res) {
          setState(() {
            markers.add(
              Marker(
                markerId: MarkerId(provider.id.toString()),
                position: LatLng(providerLat, providerLng),
                icon: BitmapDescriptor.fromBytes(res.buffer.asUint8List()),
                visible: true,
                infoWindow: InfoWindow(
                  title: provider.name,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditingServicesPage(
                              items: widget.items!,
                              userLocation: userLatLang,
                              type: widget.type!,
                              providerId: provider.id.toString(),
                            ),
                      ),
                    );
                  },
                ),
              ),
            );
          });
        });

        setState(() {
          loading = true;
        });

        // Process branches
      }

    // Process branches

    setState(() {
      loading = false;
    });
  }
}

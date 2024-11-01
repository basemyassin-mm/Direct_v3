import 'dart:async';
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

  LatLng? userLatLang;
  Set<Marker> markers = {};
  Completer<GoogleMapController> _controller = Completer();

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
      getProvidersFromServicesOnMapPage(context, widget.type!, widget.items!,
              position.longitude, position.latitude)
          .then((response) {
        setState(() {
          if (response.providers!.length == 0) {
            noProviders = true;
          } else {
            noProviders = false;
            providersList!.add(response);
            loadingProvider = false;

            userLatLang = LatLng(
                double.parse(providersList![0].providers![0].lat!),
                double.parse(providersList![0].providers![0].lang!));
            _Location = CameraPosition(
              target: LatLng(double.parse(providersList![0].providers![0].lat!),
                  double.parse(providersList![0].providers![0].lang!)),
              zoom: 13.4746,
            );
            fetchProviders(serviceId);
          }
        });
      });
    });
    super.initState();
  }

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
                  child: SearchMapPlaceWidget(
                    apiKey: "${Constant.GOOGLE_MAPS_APIS_KEY}",
                    language: 'ar',
                    placeholder: "${tr('search')}",
                    iconColor: Colors.red,
                    onSelected: (Place place) async {
                      final geolocation = await place.geolocation;
                      FocusScope.of(context).requestFocus(new FocusNode());

                      setState(() {
                        loadingProvider = true;
                        loading = true;
                        markers.clear();
                        providersList!.clear();
                        userLatLang = geolocation.coordinates;
                        getProvidersFromServicesOnMapPage(
                                context,
                                widget.type!,
                                widget.items!,
                                userLatLang!.longitude,
                                userLatLang!.latitude)
                            .then((response) {
                          setState(() {
                            if (response.providers!.length == 0) {
                              noProviders = true;
                              loadingProvider = false;
                              loading = false;
                            } else {
                              noProviders = false;
                              providersList!.add(response);
                              loadingProvider = false;

                              userLatLang = LatLng(
                                  double.parse(
                                      providersList![0].providers![0].lat!),
                                  double.parse(
                                      providersList![0].providers![0].lang!));
                              _Location = CameraPosition(
                                target: LatLng(
                                    double.parse(
                                        providersList![0].providers![0].lat!),
                                    double.parse(
                                        providersList![0].providers![0].lang!)),
                                zoom: 13.4746,
                              );
                              fetchProviders(serviceId);
                            }
                          });
                        });
                      });

                      final GoogleMapController controller =
                          await _controller.future;
                      final CameraPosition _userLocation =
                          CameraPosition(target: userLatLang!, zoom: 13.4746);
                      controller.animateCamera(
                          CameraUpdate.newCameraPosition(_userLocation));
                    },
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  Widget mapWidget() {
    if (_Location != null) {
      return Stack(
        children: <Widget>[
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _Location!,
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomGesturesEnabled: true,
            mapToolbarEnabled: true,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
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
                          initialPage: 0,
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
                              _Location = CameraPosition(
                                target: LatLng(
                                  double.parse(
                                    providersList![0]
                                        .providers![_current]
                                        .lat!
                                        .replaceAll(',', ''),
                                  ),
                                  double.parse(
                                    providersList![0]
                                        .providers![_current]
                                        .lang!
                                        .replaceAll(',', ''),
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
                                            claimId: widget.claimId!,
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
                                        "$DOMAIN_URL/fontawsomepng/flask_64_64.png")),
                              );
                            },
                          );
                        }).toList(),
                      ),
          ),
          loading == true
              ? Positioned(
                  top: 180,
                  left: 0,
                  right: 0,
                  child: Center(child: CircularProgressIndicator()))
              : Container(),
        ],
      );
    } else {
      return Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            noProviders!
                ? Text("${tr('no_providers')}")
                : SpinKitFadingCircle(
                    color: Color.fromRGBO(240, 3, 20, 1.0),
                    size: 50.0,
                  ),
            SizedBox(
              height: 15,
            ),
            // Text("${AppLocalizations.of(context).tr('open_gps')}" , style: TextStyle(fontSize: 14),)
          ],
        ),
      );
    }
  }

  //@TODO fetching nearby Providers
  Future<void> fetchProviders(String serviceId) async {
    setState(() {
      loading = true;
    });

    if (providersList![0].providers!.length == 0) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("${tr('no_providers')}")));
    } else {
      for (int i = 0; i < providersList![0].providers!.length; i++) {
        convertPngToMapMarker("$DOMAIN_URL/fontawsomepng/flask_64_64.png")
            .then((res) {
          setState(() {
            markers.add(Marker(
              markerId: MarkerId("${providersList![0].providers![i].id}"),
              visible: true,
              position: LatLng(
                double.parse(providersList![0].providers![i].lat!.replaceAll(',', '')),
                double.parse(providersList![0].providers![i].lang!.replaceAll(',', '')),
              ),
              icon: BitmapDescriptor.fromBytes(res.buffer.asUint8List()),
              //   icon: BitmapDescriptor.defaultMarkerWithHue(60.0),

              infoWindow: InfoWindow(
                title: providersList![0].providers![i].name,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditingServicesPage(
                        items: widget.items,
                        claimId: widget.claimId,
                        type: widget.type,
                        providerId:
                            providersList![0].providers![i].id.toString(),
                      ),
                    ),
                  );
                },
              ),
            ));
          });
        });
      }

      setState(() {
        loading = false;
      });
    }
  }
}

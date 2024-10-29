import 'dart:async';
import 'dart:ui';
import 'package:app_settings/app_settings.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:directapp/Model/MapModel.dart';
import 'package:directapp/UI/HomePage.dart';
import 'package:directapp/UI/ProviderDetailsPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/EditingDrugsPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CircleWidget.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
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

class ChooseDrugsProviderFromMap extends StatefulWidget {
  const ChooseDrugsProviderFromMap({
    Key? key,
    this.type,
    this.lat,
    this.long,
    this.items,
  }) : super(key: key);

  final String? type;
  final double? lat;
  final double? long;
  final List<DrugsData>? items;

  @override
  _ChooseDrugsProviderFromMapState createState() =>
      _ChooseDrugsProviderFromMapState();
}

class _ChooseDrugsProviderFromMapState
    extends State<ChooseDrugsProviderFromMap> with TickerProviderStateMixin {
  CameraPosition? _location;

  String serviceId = "&sprovider_category_id=2";
  List<ProviderCategoriesModelAPI> providersCategoryList = [];
  int _current = 0;
  List<ProvidersFromTypeModelAPI> providersList = [];

  LatLng? userLatLng;
  Set<Marker> markers = {};
  Completer<GoogleMapController> _controller = Completer();

  bool loading = true;
  bool loadingProvider = true;

  @override
  void initState() {
    super.initState();
    checkLocationAndFetchProviders();
  }

  Future<void> checkLocationAndFetchProviders() async {
    bool locationEnabled = await isLocationOpen();
    if (!locationEnabled) {
      showLocationDialog();
    } else {
      Position position = await getCurrentLocation();
      await getProvidersFromDrugsOnMapPage(
        context,
        widget.type!,
        widget.items!,
        position.longitude,
        position.latitude,
      ).then((response) {
        setState(() {
          providersList.add(response);
          loadingProvider = false;
          userLatLng = LatLng(
            double.parse(providersList[0].providers![0].lat!),
            double.parse(providersList[0].providers![0].lang!),
          );
          _location = CameraPosition(
            target: userLatLng!,
            zoom: 13.4746,
          );
          fetchProviders(serviceId);
        });
      });
    }
  }

  void showLocationDialog() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${tr('open_gps')}')));
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("${tr('open_gps')}"),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                AppSettings.openAppSettings(type: AppSettingsType.location);
                Navigator.pop(context);
              },
              child: Text("${tr('confirm')}"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text("${tr('cancel')}"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(tr('choose_your_provider')),
        backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: ClipRRect(
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(25),
          topLeft: Radius.circular(25),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromRGBO(245, 245, 245, 1.0),
          ),
          child: mapWidget(),
        ),
      ),
    );
  }

  Widget mapWidget() {
    if (_location != null) {
      return Stack(
        children: <Widget>[
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _location!,
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomGesturesEnabled: true,
            mapToolbarEnabled: false,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
          ),
          Positioned(
            bottom: 25,
            right: 0,
            left: 0,
            child: loadingProvider
                ? const Center(child: CircularProgressIndicator())
                : CarouselSlider(
              items: providersList[0].providers!.map((provider) {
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
                              builder: (context) => EditingDrugsPage(
                                items: widget.items!,
                                type: widget.type!,
                                providerId: provider.id.toString(),
                              ),
                            ),
                          );
                        },
                        child: providerFromMapCardWidget(
                          context,
                          provider,
                          widget,
                          "$DOMAIN_URL/fontawsomepng/pills_64_64.png",
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
              options: CarouselOptions(
                height: MediaQuery.of(context).size.height / 5,
                initialPage: 0,
                scrollPhysics: const BouncingScrollPhysics(),
                enlargeCenterPage: true,
                autoPlay: false,
                reverse: true,
                enableInfiniteScroll: false,
                aspectRatio: 15.0,
                scrollDirection: Axis.horizontal,
                onPageChanged: (index,reason) {
                  setState(() {
                    _current = index;
                    _location = CameraPosition(
                      target: LatLng(
                        double.parse(providersList[0].providers![_current].lat!),
                        double.parse(providersList[0].providers![_current].lang!),
                      ),
                      zoom: 18.4746,
                    );
                    _animateCamera();
                  });
                },
              ),
            ),
          ),
          if (loading)
            const Positioned(
              top: 180,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      );
    } else {
      return const Center(
        child: SpinKitFadingCircle(
          color: Color.fromRGBO(240, 3, 20, 1.0),
          size: 50.0,
        ),
      );
    }
  }

  Future<void> _animateCamera() async {
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(_location!));
  }

  Future<void> fetchProviders(String serviceId) async {
    setState(() {
      loading = true;
    });

    if (providersList.isEmpty || providersList[0].providers!.isEmpty) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("لا يوجد مقدمين خدمات بالقرب منك")));
      return;
    }

    for (var provider in providersList[0].providers!) {
      final res = await convertPngToMapMarker("$DOMAIN_URL/fontawsomepng/pills_64_64.png");
      markers.add(Marker(
        markerId: MarkerId("${provider.id}"),
        position: LatLng(
          double.parse(provider.lat!),
          double.parse(provider.lang!),
        ),
        icon: BitmapDescriptor.fromBytes(res.buffer.asUint8List()),
        infoWindow: InfoWindow(
          title: provider.name,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditingDrugsPage(
                  items: widget.items!,
                  type: widget.type!,
                  providerId: provider.id.toString(),
                ),
              ),
            );
          },
        ),
      ));
    }

    setState(() {
      loading = false;
    });
  }
}

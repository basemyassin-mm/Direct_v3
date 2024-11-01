import 'dart:async';
import 'dart:ui' as ui;
import 'package:app_settings/app_settings.dart';
import 'package:directapp/Model/MapModel.dart';
import 'package:directapp/UI/ProviderDetailsPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/constant.dart';
import 'package:directapp/googlesearch/search_map_place.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:http/http.dart' as http;
import 'package:circular_menu/circular_menu.dart';

class MapPage extends StatefulWidget {
  final String? serviceId;
  const MapPage({Key? key, this.serviceId}) : super(key: key);

  @override
  State<MapPage> createState() => MapSampleState();
}

class MapSampleState extends State<MapPage> with TickerProviderStateMixin {
  bool showOptions = false;

  void toggleOptions() {
    setState(() {
      showOptions =
      !showOptions; // Toggling the visibility of additional options
    });
  }
  CameraPosition? _Location;

  String serviceId = "";
  List<Categories> providersCategoryList = [];
  PanelController? panelController;

  LatLng? userLatLng;
  BitmapDescriptor? markerIcon;
  Set<Marker> markers = {};
  Completer<GoogleMapController> _controller = Completer();

  bool? cameraMoved;
  bool? loading;
  bool? loadingList;
  Future<void> checkLocationPermission() async {
    PermissionStatus status = await Permission.location.status;
    if (!status.isGranted) {
      // Request permission if not already granted
      status = await Permission.location.request();
    }

    if (status.isGranted) {
      print("Location permission granted.");
      isLocationOpen().then((value) {
        if (value == false) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text("${tr("open_gps")}")));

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
      fetchProvidersCategory(context).then((response) {
        print('Response: $response');

        if (response != null && response.categories != null) {
          providersCategoryList.addAll(response.categories!);
          providersCategoryList.insert(
              0,
              Categories(
                  name: NameProvider(ar: "", en: ""),
                  id: providersCategoryList.length + 1,
                  checked: false));
        } else {
          print('Response or categories is null');
        }

        setState(() {
          loadingList = false;
        });
      }).catchError((error) {
        print('Error fetching categories: $error');
        setState(() {
          loadingList = false;
        });
      });


      getCurrentLocation().then((position) {
        setState(() {
          userLatLng = LatLng(position.latitude, position.longitude);
          _Location = CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 13.4746,
          );
          fetchProviders(serviceId);
        });
      });
      cameraMoved = false;
    } else {
      print("Location permission denied.");
      // Handle the case when permission is denied (optional)
    }
  }
  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    loadingList = true;
    loading = true;
    panelController = new PanelController();
    checkLocationPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mapWidget(),
    );
  }

  Widget mapWidget() {
    if (_Location != null) {
      markers.add(
        Marker(
          markerId: const MarkerId("1"),
          visible: true,
          position: userLatLng!,
          icon: cameraMoved!
              ? BitmapDescriptor.defaultMarkerWithHue(0.0)
              : BitmapDescriptor.defaultMarkerWithHue(0.0),
          zIndex: 1,
          draggable: false,
          alpha: cameraMoved == true ? 0.0 : 1.0,
          onDragEnd: (position) {
            setState(() {
              markers.clear();
              userLatLng = LatLng(position.latitude, position.longitude);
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
            onCameraMove: (cameraPosition) {
              if (cameraMoved!) {
                setState(() {
                  userLatLng = cameraPosition.target;
                });
              }
            },
            circles: cameraMoved!
                ? Set.of([Circle(circleId: const CircleId("0"))])
                : Set.of([
                    Circle(
                      circleId: const CircleId("1"),
                      radius: 2000,
                      visible: true,
                      fillColor: const Color.fromRGBO(240, 3, 20, 1.0)
                          .withOpacity(0.1),
                      strokeWidth: 1,
                      strokeColor: const Color.fromRGBO(240, 3, 20, 1.0),
                      center: userLatLng!,
                    ),
                  ]),
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
          ),
          if (cameraMoved!)
            Center(child: Image.asset('assets/pin.png'))
          else
            Container(),
          Positioned(
            top: 30,
            left: 10,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 30,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          Positioned(
            top: 90,
            left: 0,
            right: 0,
            child: Center(
              child: SearchMapPlaceWidget(
                apiKey: "${Constant.GOOGLE_MAPS_APIS_KEY}",
                language: 'ar',
                placeholder: tr('search'),
                iconColor: Colors.red,
                onSelected: (Place place) async {
                  print(place.description);
                  final geolocation = await place.geolocation;
                  getCurrentLocation().then((position) async {
                    setState(() {
                      markers.clear();
                      userLatLng = geolocation.coordinates;
                      fetchProviders(serviceId);
                    });
                    print(userLatLng);
                    final GoogleMapController controller =
                        await _controller.future;
                    final CameraPosition _userLocation =
                        CameraPosition(target: userLatLng!, zoom: 13.4746);
                    controller.animateCamera(
                        CameraUpdate.newCameraPosition(_userLocation));
                  });
                },
              ),
            ),
          ),
          if (loading!)
            Positioned(
                top: 180,
                left: 0,
                right: 0,
                child: Center(child: CircularProgressIndicator())),
          Positioned(
            bottom: MediaQuery.of(context).size.height / 7,
            right: 20,
            child:Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Visibility(
                  visible:
                  showOptions, // Show the options only if showOptions is true
                  child: Column(
                    children: [
                      allowCameraMoved(),
                      SizedBox(height: 16.0),
                      getUserLocationButton(),
                    ],
                  ),
                ),
                SizedBox(height: 16.0),
                FloatingActionButton(
                  onPressed: () {
                    // When the main FAB is pressed,
                    // toggleOptions is called
                    toggleOptions();
                  },child: Icon(  showOptions ? Icons.close : Icons.menu,size: 30,color: Colors.white,),
                  backgroundColor: Colors.red,
                ),
              ],
            ),
          ),
          SlidingUpPanel(
            minHeight: 80.0,
            controller: panelController,
            color: Color.fromRGBO(247, 247, 247, 1.0),
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(15), topLeft: Radius.circular(15)),
            panel: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(25)),
                  width: 50,
                  height: 5,
                ),
                SizedBox(
                  height: 10,
                ),
                Text(
                "${tr('search_providers_service_type')}",
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
                fetchProvidersCategoryWidget(
                    providersCategoryList, panelController!)
              ],
            ),
          ),
        ],
      );
    } else {
      return Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SpinKitFadingCircle(
              color: Color.fromRGBO(240, 3, 20, 1.0),
              size: 50.0,
            ),
            SizedBox(
              height: 15,
            ),
          ],
        ),
      );
    }
  }

  //@TODO get current user location
  Future<Position> getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return position;
  }

  Future<bool> isLocationOpen() async {
    var isGpsEnabled = await Geolocator.isLocationServiceEnabled();
    return isGpsEnabled;
  }

  //@TODO get user location
  Future<void> userLocation() async {
    try {
      // Get the current location
      final position = await getCurrentLocation();

      setState(() {
        markers.clear();
        userLatLng = LatLng(position.latitude, position.longitude);
      });

      // Log user location
      print(userLatLng);

      // Ensure the controller is ready before using it
      final GoogleMapController controller = await _controller.future;

      // Move the camera to the user's location
      final CameraPosition _userLocation = CameraPosition(
        target: userLatLng!,
        zoom: 13.4746,
      );

      controller.animateCamera(CameraUpdate.newCameraPosition(_userLocation));

      // Fetch providers with the updated user location
      await fetchProviders(serviceId);
    } catch (e) {
      // Handle exceptions (e.g., location not found)
      print("Error getting user location: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unable to get user location")),
      );
    }
  }

  Widget fetchProvidersCategoryWidget(
      List<Categories> providersCategoryList, PanelController panelController) {
    MapModel mapModel = Provider.of<MapModel>(context);
    if (loadingList == false) {
      if (providersCategoryList.length == 0) {
        return Center(child: Text("${tr('no_data')}"));
      } else {
        return new GridView.builder(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          itemCount: providersCategoryList.length,
          itemBuilder: (BuildContext buildContext, int index) => new InkWell(
              child: Card(
                elevation: 1,
                clipBehavior: Clip.none,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    side: providersCategoryList[index].checked!
                        ? BorderSide(width: 1, color: Colors.red)
                        : BorderSide(width: 1, color: Colors.white)),
                color: providersCategoryList[index].checked!
                    ? Color.fromRGBO(255, 224, 224, 1.0)
                    : Colors.white,

//                mapModel.getServiceId() ==
//                    providersCategoryList[index].id
//                    ? Colors.black
//                    : Colors.red,

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Column(children: <Widget>[
                      FadeInImage(
                        image: providersCategoryList[index].iconUrl != null && providersCategoryList[index].iconUrl!.isNotEmpty
                            ? NetworkImage(providersCategoryList[index].iconUrl!) as ImageProvider<Object>
                            : AssetImage('assets/logo.png') as ImageProvider<Object>, // Cast to ImageProvider<Object>
                        width: 24,
                        height: 24,
                        placeholder: AssetImage('assets/logo.png'),
                        imageErrorBuilder: (context, error, stackTrace) {
                          return Image.asset('assets/alternate_image.png', width: 24, height: 24);
                        },
                      ),

                      providersCategoryList.length ==
                              providersCategoryList[index].id
                          ? Text("${tr('all_services')}",
                              style:
                                  TextStyle(fontSize: 15, color: Colors.grey))
                          : Text(
                              Localizations.localeOf(context).languageCode ==
                                      "ar"
                                  ? providersCategoryList[index].name!.ar!
                                  : providersCategoryList[index].name!.en!,
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(fontSize: 15, color: Colors.black),
                            ),
                    ]),
                  ],
                ),
              ),
              onTap: () {
                setState(() {
                  for (int i = 0; i < providersCategoryList.length; i++) {
                    providersCategoryList[i].checked = false;
                  }
                  providersCategoryList[index].checked = true;
                });
                if (providersCategoryList.length ==
                    providersCategoryList[index].id) {
                  fetchProviders("");
                } else {
                  fetchProviders(
                      "&sprovider_category_id=${providersCategoryList[index].id}");
                  print(
                      "&sprovider_category_id=${providersCategoryList[index].id}");
                }
                setState(() {
                  markers.clear();
                });
                panelController.show();
              }),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 10),
        );
      }
    } else {
      return Center(child: CircularProgressIndicator());
    }
  }

  Future<void> fetchProviders(String serviceId) async {


    // Fetch provider data
    final response = await fetchProviderForMap(context, userLatLng!, serviceId);
    setState(() {
      loading = true;
    });
    // Check if there are no branches
    if (response.branches!.isEmpty) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("لا يوجد مقدمين خدمات بالقرب منك")));
      return; // Exit early, ensuring a Future is returned
    }

    // Process branches
    for (var branch in response.branches!) {
      // Convert icon URL to Bitmap
      final res = await convertPngToMapMarker(branch.iconUrl!);

      // Try to parse latitude and longitude
      double latitude;
      double longitude;

      try {
        latitude = double.parse(branch.lat!.trim().replaceAll(',', '.'));
        longitude = double.parse(branch.lang!.trim().replaceAll(',', '.'));
      } catch (e) {
        print('Error parsing lat/lng for branch ${branch.id}: $e');
        continue; // Skip this branch if parsing fails
      }

      setState(() {
        markers.add(
          Marker(
            markerId: MarkerId(branch.id.toString()),
            visible: true,
            position: LatLng(latitude, longitude), // Use parsed values
            icon: BitmapDescriptor.fromBytes(res.buffer.asUint8List()),
            infoWindow: InfoWindow(
              title: branch.provider,
              snippet: branch.address,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProviderDetailsPage(
                      title: branch.provider,
                      address: branch.address,
                      branchPhone: branch.branchPhone,
                      phone: branch.contactPhone,
                      long: branch.lang,
                      lat: branch.lat,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      });
    }

    // End loading state
    setState(() {
      loading = false;
    });
  }


  //TODO: getLocationFloatActionButton
  Widget getUserLocationButton() {
    return FloatingActionButton(
      backgroundColor: Colors.red,
      onPressed: userLocation,
      tooltip: "موقعك الحالي",
      heroTag: "location",
      child: Icon(Icons.my_location,size:30,color: Colors.white,),
    );
  }

  Widget allowCameraMoved() {
    return Container(
      child: cameraMoved == true
          ? FloatingActionButton(
        backgroundColor: Colors.red,
              onPressed: () {
                setState(() {
                  if (cameraMoved == true) {
                    fetchProviders(serviceId);
                  }
                  cameraMoved = false;
                });
              },
              tooltip: "تأكيد الموقع",
              heroTag: "pin",
              child: Icon(Icons.done,size:35,color: Colors.white,),
            )
          : FloatingActionButton(
        backgroundColor: Colors.red,
              onPressed: () {
                setState(() {
                  cameraMoved = true;
                  markers.clear();
                });
              },
              tooltip: "التحريك علي الخريطة",
              heroTag: "pin",
              child: Icon(Icons.edit_location,size:30,color: Colors.white,),
            ),
    );
  }

  Future<dynamic> convertPngToMapMarker(String url) async {
    var iconUrl = url;
    var request = await http.get(Uri.parse(iconUrl));
    var bytes = request.bodyBytes;
    return bytes;
  }
}

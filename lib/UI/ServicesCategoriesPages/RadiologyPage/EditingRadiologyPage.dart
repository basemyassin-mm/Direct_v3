import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/RadiologyPage/RadiologyCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ServicePage/ServicesCheckoutPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CircleWidget.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditingRadiologyPage extends StatefulWidget {
  EditingRadiologyPage(
      {Key? key,
      this.type,
      this.items,
      this.claimId,
      this.providerId,
      this.doctorName,
      this.title,
      this.categoryId,
      this.userLocation})
      : super(key: key);

  final String? type;
  final List<DataServices>? items;
  final String? claimId;
  final String? providerId;
  final String? doctorName;
  final String? title;
  final String? categoryId;
  final LatLng? userLocation;

  @override
  _EditingRadiologyPageState createState() => _EditingRadiologyPageState();
}

class _EditingRadiologyPageState extends State<EditingRadiologyPage> {
  int _current = 0;

  List<ProvidersFromTypeModelAPI>? providersList;
  bool loadingProviders = true;
  bool loadingItems = true;
  bool changeInItem = false;
  String totalPrice = "";
  dynamic grossPrice = 0.0;

  List<DataServices>? serviceList;

  //@TODO get current user location
  Future<Position> getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return position;
  }

  @override
  void initState() {
    // TODO: implement initState
    providersList = [];
    serviceList = [];
    isLocationOpen().then((value) {
      if (value == false) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${tr('open_gps')}')));
      } else {}
    });

    getProvidersFromServicesOnMapPage(context, widget.type!, widget.items!,
            widget.userLocation!.longitude, widget.userLocation!.latitude)
        .then((response) {
      setState(() {
        providersList!.add(response);
        for (int i = 0; i < providersList![0].providers!.length; i++) {
          if (providersList![0].providers![i].id.toString() ==
              widget.providerId) {
            _current = i;
            totalPrice =
                providersList![0].providers![i].totalFinalNetPrice.toString();
            grossPrice =
                providersList![0].providers![i].totalGrossPrice.toString();
          }
        }
        loadingProviders = false;
      });
      getPricedClaimCategoryWithProviderServicesPage(
              context,
              providersList![0].providers![_current].id.toString(),
              widget.type!,
              widget.items!)
          .then((response) {
        setState(() {
          setState(() {
            for (int i = 0; i < response.items!.length; i++) {
              serviceList!.add(DataServices(
                  net: response.items![i].finalNetPrice.toString(),
                  gross: response.items![i].grossPrice.toString(),
                  id: response.items![i].id,
                  name: response.items![i].name,
                  check: true));
            }
            loadingItems = false;
          });
        });
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text("${tr('confirm')}"),
          backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
        ),
        floatingActionButton: SizedBox(
          width: MediaQuery.of(context).size.width / 1.1,
          height: MediaQuery.of(context).size.height / 14,
          child: loadingItems
              ? Container()
              : FloatingActionButton.extended(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  elevation: 2,
                  onPressed: () {},
                  label: Container(
                    width: MediaQuery.of(context).size.width / 1.1,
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
                    child: !changeInItem
                        ? InkWell(
                            child: payButtonInPay(
                                context, totalPrice, "${tr('confirm')}"),
                            onTap: () async {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RadiologyCheckoutPage(
                                      payAmount: totalPrice,
                                      grossPrice: grossPrice,
                                      createClaimsServicesList: serviceList!,
                                      type: "services"),
                                ),
                              );
                            },
                          )
                        : InkWell(
                            child: Center(
                                child: Text("${tr('checkout')}",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold))),
                            onTap: () async {
                              List<DataServices>? checkedList;
                              setState(() {
                                checkedList = serviceList!
                                    .where((i) => i.check == true)
                                    .toList();
                              });
                              getPricedClaimCategoryWithProviderServicesPage(
                                      context,
                                      providersList![0]
                                          .providers![_current]
                                          .id
                                          .toString(),
                                      widget.type!,
                                      checkedList!)
                                  .then((response) {
                                print(response.items!.length);
                                setState(() {
                                  serviceList!.removeWhere(
                                      (item) => item.check == false);
                                  changeInItem = false;
                                  totalPrice =
                                      response.totalFinalNetPrice.toString();
                                  grossPrice =
                                      response.totalGrossPrice.toString();
                                });
                              });
                            },
                          ),
                  ),
                ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topRight: Radius.circular(25), topLeft: Radius.circular(25)),
            ),
            child: Container(
              width: MediaQuery.of(context).size.width,
              child: loadingProviders
                  ? Center(
                      child: CircularProgressIndicator(),
                    )
                  : SingleChildScrollView(
                      physics: BouncingScrollPhysics(),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SizedBox(
                              height: 10,
                            ),
                            CarouselSlider(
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
                                onPageChanged: (index, reason) {
                                  setState(() {
                                    loadingItems = true;
                                    _current = index;
                                  });

                                  getPricedClaimCategoryWithProviderServicesPage(
                                          context,
                                          providersList![0]
                                              .providers![index]
                                              .id
                                              .toString(),
                                          widget.type!,
                                          widget.items!)
                                      .then((response) {
                                    setState(() {
                                      serviceList!.clear();
                                      for (int i = 0;
                                          i < response.items!.length;
                                          i++) {
                                        serviceList!.add(DataServices(
                                            net: response
                                                .items![i].finalNetPrice
                                                .toString(),
                                            gross:
                                                response.items![i].grossPrice,
                                            id: response.items![i].id,
                                            name: response.items![i].name,
                                            check: true));
                                        totalPrice = providersList![0]
                                            .providers![_current]
                                            .totalFinalNetPrice
                                            .toString();
                                        grossPrice = providersList![0]
                                            .providers![_current]
                                            .totalGrossPrice
                                            .toString();
                                      }
                                      loadingItems = false;
                                    });
                                  });
                                },
                              ),
                              items:
                                  providersList![0].providers!.map((provider) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return providerCard(
                                        context, provider, widget);
                                  },
                                );
                              }).toList(),
                            ),

                            SizedBox(
                              height: 10,
                            ),
                            //Added Listview card

                            loadingItems
                                ? Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : serviceList!.length == 0
                                    ? Center(
                                        child: Text("${tr('no_data')}"),
                                      )
                                    : ListView.builder(
                                        itemCount: serviceList!.length,
                                        shrinkWrap: true,
                                        physics: BouncingScrollPhysics(),
                                        itemBuilder: (context, index) {
                                          return servicesWidget(
                                              context, serviceList!, index, () {
                                            setState(() {
                                              serviceList![index].check =
                                                  !serviceList![index].check;
                                              changeInItem = true;
                                            });
                                          });
                                        }),
                            SizedBox(
                              height: 50,
                            ),
                          ]),
                    ),
            )),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    Navigator.pop(context);
    return true;
  }
}

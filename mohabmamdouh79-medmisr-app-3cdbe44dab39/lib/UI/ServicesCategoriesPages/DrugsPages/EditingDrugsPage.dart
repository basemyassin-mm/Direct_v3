import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UI/Prescription/ItemsCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/DrugsCheckoutPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CircleWidget.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditingDrugsPage extends StatefulWidget {
  EditingDrugsPage(
      {Key? key, this.type, this.items, this.claimId, this.providerId})
      : super(key: key);
  final String? type;
  final List<DrugsData>? items;
  final String? claimId;
  final String? providerId;

  @override
  _EditingDrugsPageState createState() => _EditingDrugsPageState();
}

class _EditingDrugsPageState extends State<EditingDrugsPage> {
  int _current = 0;

  List<ProvidersFromTypeModelAPI>? providersList;
  List<DrugsData>? drugsList;
  bool loadingProviders = true;
  bool loadingDrugs = true;
  bool changeInItem = false;
  dynamic totalPrice = 0.0;
  dynamic grossPrice = 0.0;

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
    drugsList = [];

    isLocationOpen().then((value) {
      if (value == false) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${tr('open_gps')}')));
      } else {}
    });
    getCurrentLocation().then((position) {
      getProvidersFromDrugsOnMapPage(context, widget.type!, widget.items!,
              position.longitude, position.latitude)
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
          getPricedClaimCategoryWithProviderDrugsPage(
                  context,
                  providersList![0].providers![_current].id.toString(),
                  widget.type!,
                  widget.items!)
              .then((response) {
            setState(() {
              for (int i = 0; i < response.items!.length; i++) {
                drugsList!.add(DrugsData(
                    name: response.items![i].name,
                    id: response.items![i].id,
                    box: response.items![i].box,
                    gross: response.items![i].grossPrice.toString(),
                    net: response.items![i].netPrice.toString(),
                    pack: response.items![i].pack));
              }

              loadingDrugs = false;
            });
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
          child: loadingDrugs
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
                                  builder: (context) => DrugsCheckoutPage(
                                      createClaimsDrugsList: drugsList,
                                      payAmount: totalPrice,
                                      grossPrice: grossPrice),
                                ),
                              );
                            },
                          )
                        : InkWell(
                            child: Center(
                                child: Text("${tr('confirm')}",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold))),
                            onTap: () async {
                              List<DrugsData>? checkedList;

                              setState(() {
                                loadingDrugs = true;
                                checkedList = drugsList!
                                    .where((i) => i.box != "0")
                                    .toList();
                                print(checkedList![0].box);
                              });

                              getPricedClaimCategoryWithProviderDrugsPage(
                                      context,
                                      providersList![0]
                                          .providers![_current]
                                          .id
                                          .toString(),
                                      widget.type!,
                                      checkedList!)
                                  .then((response) {
                                setState(() {
                                  checkedList!.clear();
                                  drugsList!
                                      .removeWhere((item) => item.box == "0");
                                  changeInItem = false;
                                  totalPrice =
                                      response.totalFinalNetPrice.toString();
                                  grossPrice =
                                      response.totalGrossPrice.toString();
                                  loadingDrugs = false;
                                });
                              });

//                    getPricedClaimCategoryWithProviderDrugsPage(context  , providersList[0].providers[_current].id.toString() , widget.type , checkedList ).then((response){
//                      setState(() {
//                        for(int i =0; i < response.items.length; i++){
//                          drugsList.add(DrugsData(name:response.items[i].name  , id: response.items[i].id ,box:response.items[i].box   ,gross:response.items[i].grossPrice.toString()   ,net: response.items[i].netPrice.toString()  ,pack: response.items[i].pack ));
//                        }
//                        drugsList.removeWhere((item)=> item.box == "0");
//                        changeInItem = false;
//                        totalPrice = response.totalFinalNetPrice.toString();
//                        grossPrice = response.totalGrossPrice.toString();
//                        loadingDrugs = false;
//
//                      });
//                    });
//                    updateClaimDrugsItems(context  , widget.type , checkedList , widget.providerId).then((response){
//                      setState(() {
//                        drugsList.removeWhere((item)=> item.box == "0");
//                        changeInItem = false;
//                        totalPrice = response.pricedClaim.totalFinalNetPrice.toString();
//                        grossPrice = response.pricedClaim.totalGrossPrice.toString();
//                      });
//                    });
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
                                height:
                                    MediaQuery.of(context).size.height / 4.5,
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
                                    loadingDrugs = true;
                                    _current = index;
                                  });

                                  getPricedClaimCategoryWithProviderDrugsPage(
                                          context,
                                          providersList![0]
                                              .providers![index]
                                              .id
                                              .toString(),
                                          widget.type!,
                                          widget.items!)
                                      .then((response) {
                                    setState(() {
                                      drugsList!.clear();
                                      for (int i = 0;
                                          i < response.items!.length;
                                          i++) {
                                        drugsList!.add(DrugsData(
                                            name: response.items![i].name,
                                            id: response.items![i].id,
                                            box: response.items![i].box,
                                            gross: response.items![i].grossPrice
                                                .toString(),
                                            net: response.items![i].netPrice
                                                .toString(),
                                            pack: response.items![i].pack));
                                      }
                                      loadingDrugs = false;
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
                            loadingDrugs
                                ? Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : drugsList!.length == 0
                                    ? Center(
                                        child: Text("${tr('no_data')}"),
                                      )
                                    : ListView.builder(
                                        itemCount: drugsList!.length,
                                        shrinkWrap: true,
                                        physics: BouncingScrollPhysics(),
                                        itemBuilder: (context, index) {
                                          return InkWell(
                                            key: Key(index.toString()),
                                            onTap: () {
                                              print(index.toString());
                                            },
                                            child: Container(
                                              margin: EdgeInsets.only(
                                                  left: 15, right: 15),
                                              child: Card(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          5.0),
                                                ),
                                                child: Container(
                                                  padding: EdgeInsets.all(10),
                                                  child: Row(
                                                    children: <Widget>[
                                                      drugsWidget(context,
                                                          index, drugsList),
                                                      Expanded(
                                                          flex: 1,
                                                          child:
                                                              boxCounterWidget(
                                                                  index))
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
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

  Widget boxCounterWidget(int index) {
    return Container(
      height: 30,
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
          borderRadius: BorderRadius.all(Radius.circular(5.0))),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: 0,
            child: roundButton(
                Icons.add,
                BorderRadius.only(
                    topRight: Radius.circular(5.0),
                    bottomRight: Radius.circular(5.0)), () {
              if (int.parse(drugsList![index].box) >= 6) {
              } else {
                setState(() {
                  drugsList![index].box =
                      (int.parse(drugsList![index].box) + 1).toString();
                  changeInItem = true;
                });
              }
            }),
          ),
          Center(
              child: Text(
            "${drugsList![index].box}",
            style: TextStyle(
                color: Color.fromRGBO(240, 3, 20, 1.0),
                fontWeight: FontWeight.bold,
                fontSize: 15),
          )),
          Positioned(
            left: 0,
            child: roundButton(
                Icons.remove,
                BorderRadius.only(
                    topLeft: Radius.circular(5.0),
                    bottomLeft: Radius.circular(5.0)), () {
              if (int.parse(drugsList![index].box) <= 0) {
              } else {
                setState(() {
                  drugsList![index].box =
                      (int.parse(drugsList![index].box) - 1).toString();
                  changeInItem = true;
                });
              }
            }),
          )
        ],
      ),
    );
  }

  Future<bool> _onWillPop() async {
    Navigator.pop(context);
    return true;
  }
}

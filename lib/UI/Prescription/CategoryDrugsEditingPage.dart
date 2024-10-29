import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shared_preferences/shared_preferences.dart';
class CategoryDrugsEditingPage extends StatefulWidget {
  CategoryDrugsEditingPage(
      {Key? key,
      this.type,
      this.items,
      this.claimId,
      this.providerId,
      this.doctorName,
      this.categoryId,
      this.title})
      : super(key: key);
  final String? type;
  final List<Items>? items;
  final String? claimId;
  final String? providerId;
  final String? doctorName;
  final String? title;
  final String? categoryId;

  @override
  _CategoryDrugsEditingPageState createState() =>
      _CategoryDrugsEditingPageState();
}

class _CategoryDrugsEditingPageState extends State<CategoryDrugsEditingPage> {
  int _current = 0;

  List<ProvidersFromTypeModelAPI>? providersList;
  List<PricedClaimCategoryWithProvidersModelAPI>? drugsList;
  bool loadingProviders = true;
  bool loadingDrugs = true;

  @override
  void initState() {
    // TODO: implement initState
    providersList = [];
    drugsList =[];

    isLocationOpen().then((value) {
      if (value == false) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('open_gps')}")));
      } else {}
    });
    getCurrentLocation().then((position) {
      getProvidersFromDrugs(context, widget.claimId!, widget.type!, widget.items!,
              position.longitude, position.latitude)
          .then((response) {
        setState(() {
          providersList!.add(response);
          for (int i = 0; i < providersList![0].providers!.length; i++) {
            if (providersList![0].providers![i].id.toString() ==
                widget.providerId) {
              _current = i;
            }
          }
          loadingProviders = false;
          getPricedClaimCategoryWithProviderDrugs(
                  context,
                  widget.claimId!,
                  providersList![0].providers![_current].id.toString(),
                  widget.type!,
                  widget.items!)
              .then((response) {
            setState(() {
              drugsList!.add(response);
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


    return  WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(widget.title!),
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
                  gradient: LinearGradient(
                    colors: [
                      Color.fromRGBO(240, 3, 20, 0.5),
                      Colors.redAccent[200] ?? Colors.redAccent,
                    ],
                    begin: const FractionalOffset(0.5, 0.0),
                    end: const FractionalOffset(0.0, 0.9),
                    stops: [0.0, 1.0],
                    tileMode: TileMode.clamp,
                  ),
                ),
                child: InkWell(
                  child: Center(
                    child: Text(
                      "${tr('confirm')}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onTap: () async {
                    SharedPreferences prefs = await SharedPreferences.getInstance();

                    List<String>? typeList = prefs.getStringList("type");
                    List<String>? categoryIdList = prefs.getStringList("category_id");
                    List<String>? providerIdList = prefs.getStringList("provider_id");

                    if (typeList == null) {
                      // Initialize lists if they don't exist
                      await prefs.setStringList("type", [widget.type!]);
                      await prefs.setStringList("category_id", [widget.categoryId!]);
                      await prefs.setStringList(
                        "provider_id",
                        [providersList![0].providers![_current].id.toString()],
                      );
                    } else {
                      // Append new values to existing lists
                      typeList.add(widget.type!);
                      categoryIdList!.add(widget.categoryId!);
                      providerIdList!.add(
                        providersList![0].providers![_current].id.toString(),
                      );
                      await prefs.setStringList("type", typeList);
                      await prefs.setStringList("category_id", categoryIdList);
                      await prefs.setStringList("provider_id", providerIdList);
                    }

                    // Filter the list to get only items with "box" not equal to "0"
                    List<ItemsProvider> checkedList = drugsList![0]
                        .items!
                        .where((i) => i.box != "0")
                        .toList();

                    // Call the API to update the claim
                    await updateClaimDrugsItems(
                      context,
                      widget.claimId!,
                      widget.type!,
                      checkedList,
                      widget.providerId!,
                    ).then((response) {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoriesPage(
                            doctorName: widget.doctorName,
                            id: widget.claimId,
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
            ),

          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          body: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                    topRight: Radius.circular(25),
                    topLeft: Radius.circular(25)),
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
                                  height: MediaQuery.of(context).size.height / 4.5,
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

                                    // Clear the current list of drugs before fetching new data
                                    drugsList!.clear();

                                    // Fetch drugs based on the selected provider
                                    getPricedClaimCategoryWithProviderDrugs(
                                        context,
                                        widget.claimId!,
                                        providersList?[0].providers?[index].id?.toString() ?? '',
                                        widget.type!,
                                        widget.items!)
                                        .then((response) {
                                      setState(() {
                                        drugsList!.add(response);
                                        loadingDrugs = false;
                                      });
                                    });
                                  },
                                ),
                                items: providersList != null && providersList![0].providers != null
                                    ? providersList![0].providers!.map((provider) {
                                  return Builder(
                                    builder: (BuildContext context) {
                                      return providerCard(context, provider, widget);
                                    },
                                  );
                                }).toList()
                                    : [Center(child: Text("No providers available"))],
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              loadingDrugs
                                  ? Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : drugsList![0].items!.length == 0
                                      ? Center(
                                          child: Text(
                                              "${tr('no_data')}"),
                                        )
                                      : ListView.builder(
                                          itemCount: drugsList![0].items!.length,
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
                                                        Expanded(
                                                          flex: 3,
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: <Widget>[
                                                              Text(
                                                                "${drugsList![0].items![index].name}",
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        15,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold),
                                                              ),
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                children: <Widget>[
                                                                  Text(
                                                                    "${drugsList![0].items![index].grossPrice}  ",
                                                                    style:
                                                                        TextStyle(
                                                                      color: Colors
                                                                          .grey
                                                                          .withOpacity(
                                                                              0.8),
                                                                      fontSize:
                                                                          14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      decoration:
                                                                          TextDecoration
                                                                              .lineThrough,
                                                                      decorationColor:
                                                                          Color.fromRGBO(
                                                                              240,
                                                                              3,
                                                                              20,
                                                                              1.0),
                                                                    ),
                                                                  ),
                                                                  RichText(
                                                                    text: TextSpan(
                                                                        text:
                                                                            "   ${drugsList![0].items![index].finalNetPrice} ",
                                                                        style: TextStyle(
                                                                            color: Colors
                                                                                .black,
                                                                            fontSize:
                                                                                15,
                                                                            fontWeight:
                                                                                FontWeight.bold),
                                                                        children: [
                                                                          TextSpan(
                                                                            text:
                                                                                " ${tr('egp')}",
                                                                            style:
                                                                                TextStyle(color: Colors.grey, fontSize: 14),
                                                                          )
                                                                        ]),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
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
              if (int.parse(drugsList![0].items![index].box) >= 6) {
              } else {
                setState(() {
                  drugsList![0].items![index].box =
                      (int.parse(drugsList![0].items![index].box) + 1).toString();
                });
              }
            }),
          ),
          Center(
              child: Text(
            "${drugsList![0].items![index].box}",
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
              if (int.parse(drugsList![0].items![index].box) <= 0) {
              } else {
                setState(() {
                  drugsList![0].items![index].box =
                      (int.parse(drugsList![0].items![index].box) - 1).toString();
                });
              }
            }),
          )
        ],
      ),
    );
  }

  Widget roundButton(icon, BorderRadius borderRadius, Function clicked) {
    return InkWell(
      child: Container(
        height: 30,
        width: 25,
        decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.2), borderRadius: borderRadius),
        child: Icon(
          icon,
          color: Colors.black,
          size: 15,
        ),
      ),
      onTap: () {
        clicked();
      },
    );
  }

  Future<bool> _onWillPop() async {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CategoriesPage(doctorName: widget.doctorName, id: widget.claimId),
      ),
    );
    return false;
  }
}

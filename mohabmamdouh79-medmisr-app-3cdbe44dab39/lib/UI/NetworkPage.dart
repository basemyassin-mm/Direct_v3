import 'dart:async';
import 'dart:convert';

import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/EgyptGovernoratesModelAPI.dart';
import 'package:directapp/UTILs/NetworkModelAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:incrementally_loading_listview/incrementally_loading_listview.dart';

class NetworkPage extends StatefulWidget {
  NetworkPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _NetworkPageState createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage> {
  String _search = "";
  String _filter_by_type = "";
  String _filter_by_city = "";
  String _filter_by_government = "";
  String _filter_by_government_id = "";
  String _filter_by_type_id = "";
  String _filter_by_city_id = "";

  int? _cityId;
  int? _serviceId;
  int? _governmentId;
  List<Data> countList = [];
  int total = 0;
  bool stop = false;
  String nextPageUrl = "";
  String finalPageUrl = "";
  String? queryURL;

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(tr('medical_network')),
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: SingleChildScrollView(
        child: Container(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 20,
            ),
            Container(
              child: Text(tr('network_page_description_sale'),
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.bold)),
              margin: EdgeInsets.only(left: 20, right: 20),
            ),
            SizedBox(
              height: 20,
            ),
            searchCard(),
            SizedBox(height: 10),
            provider_Service_Category_Card(),
            SizedBox(height: 10),
            Row(
              children: <Widget>[
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: cityCategoryCard(),
                  flex: 1,
                ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: governmentCategoryCard(),
                  flex: 1,
                ),
                SizedBox(
                  width: 20,
                ),
              ],
            ),
            SizedBox(
              height: 20,
            ),
            InkWell(
              child: Center(
                child: Container(
                    margin: EdgeInsets.only(right: 20, left: 20),
                    height: 50,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.0),
                        color: Color.fromRGBO(240, 3, 20, 1.0)),
                    child: Center(
                      child: Text(
                        tr('search'),
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    )),
              ),
              onTap: () {
                print(_search + " " + _filter_by_city + " " + _filter_by_type);
                fetchNetwork(
                        "getNetworkList?query=${_search}${_filter_by_government_id}${_filter_by_city_id}${_filter_by_type_id}&limit=15",
                        context)
                    .then((resonse) {
                  setState(() {
                    countList.clear();
                    countList.addAll(resonse!.branches!.data!);
                    total = resonse.branches!.total!;
                    countList.length == 0
                        ? nextPageUrl = ""
                        : nextPageUrl.isEmpty
                            ? nextPageUrl = ""
                            : nextPageUrl = resonse.branches!.nextPageUrl
                                    .toString()
                                    .replaceAll(
                                        "http://34.65.101.253/api/v1/patients/",
                                        "") +
                                "&query=${_search}${_filter_by_government_id}${_filter_by_city_id}${_filter_by_type_id}&limit=15";
                    countList.length == 0
                        ? finalPageUrl = ""
                        : finalPageUrl = resonse.branches!.lastPageUrl!
                                .replaceAll(
                                    "http://34.65.101.253/api/v1/patients/",
                                    "") +
                            "&query=${_search}${_filter_by_government_id}${_filter_by_city_id}${_filter_by_type_id}&limit=15";
                  });
                });
              },
              borderRadius: BorderRadius.circular(10),
            ),
            SizedBox(height: 10),
            nextPageUrl.contains(finalPageUrl) == true ||
                    nextPageUrl.toString().contains("null")
                ? Container()
                : CircularProgressIndicator()
          ],
        )),
      ),
    );
  }

  Widget searchCard() {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: EdgeInsets.only(left: 20, right: 20),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 20,
            height: 55,
          ),
          Expanded(
            child: TextField(
              textAlign: TextAlign.center,
              autocorrect: true,
              onChanged: (val) {
                _search = val;
              },
              maxLength: 250,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: tr('search'),
                  counterText: ""),
            ),
          ),
          SizedBox(
            width: 20,
            height: 55,
          ),
        ],
      ),
    );
  }

  Widget provider_Service_Category_Card() {
    return Card(
      margin: EdgeInsets.only(left: 20, right: 20),
      elevation: 1,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () {
            showDialog(
                context: context,
                builder: (BuildContext context) => Padding(
                    padding: EdgeInsets.all(50),
                    child: Material(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white,
                      child: Container(
                          padding: EdgeInsets.all(20),
                          child: FutureBuilder<ProviderCategoriesModelAPI?>(
                            future: fetchProvidersCategory(context),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                snapshot.data!.categories!.insert(
                                    0,
                                    Categories(
                                        name: NameProvider(ar: "", en: ""),
                                        id: snapshot.data!.categories!.length +
                                            1));
                                return new ListView.builder(
                                    addAutomaticKeepAlives: true,
                                    shrinkWrap: true,
                                    physics: ClampingScrollPhysics(),
                                    itemCount:
                                        snapshot.data!.categories!.length,
                                    itemBuilder: (BuildContext buildContext,
                                            int index) =>
                                        new Container(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              ListTile(
                                                onTap: () {
                                                  if (snapshot.data!.categories!
                                                          .length ==
                                                      snapshot
                                                          .data!
                                                          .categories![index]
                                                          .id) {
                                                    setState(() {
                                                      _filter_by_type = "";
                                                      _filter_by_type_id = "";
                                                      _serviceId = snapshot
                                                          .data!
                                                          .categories![index]
                                                          .id;
                                                      Navigator.pop(context);
                                                    });
                                                  } else {
                                                    setState(() {
                                                      _filter_by_type = Localizations
                                                                      .localeOf(
                                                                          context)
                                                                  .languageCode ==
                                                              "ar"
                                                          ? snapshot
                                                              .data!
                                                              .categories![index]
                                                              .name!
                                                              .ar!
                                                          : snapshot
                                                              .data!
                                                              .categories![index]
                                                              .name!
                                                              .en!;
                                                      _filter_by_type_id =
                                                          "&sprovider_category_id=${snapshot.data!.categories![index].id}";
                                                      _serviceId = snapshot
                                                          .data!
                                                          .categories![index]
                                                          .id;
                                                      Navigator.pop(context);
                                                    });
                                                  }
                                                },
                                                contentPadding:
                                                    EdgeInsets.all(0.0),
                                                title: snapshot
                                                            .data!
                                                            .categories!
                                                            .length ==
                                                        snapshot
                                                            .data!
                                                            .categories![index]
                                                            .id
                                                    ? Text(tr('choose_service'),
                                                        style: TextStyle(
                                                            fontSize: 15,
                                                            color: Colors.grey))
                                                    : Text(
                                                        Localizations.localeOf(
                                                                        context)
                                                                    .languageCode ==
                                                                "ar"
                                                            ? snapshot
                                                                .data!
                                                                .categories![
                                                                    index]
                                                                .name!
                                                                .ar!
                                                            : snapshot
                                                                .data!
                                                                .categories![
                                                                    index]
                                                                .name!
                                                                .en!,
                                                        style: TextStyle(
                                                            fontSize: 15,
                                                            color:
                                                                Colors.black),
                                                      ),
                                                leading: _serviceId ==
                                                        snapshot
                                                            .data!
                                                            .categories![index]
                                                            .id
                                                    ? Icon(
                                                        Icons.check,
                                                        color: Color.fromRGBO(
                                                            240, 3, 20, 1.0),
                                                      )
                                                    : Icon(
                                                        Icons.check,
                                                        color: Color.fromRGBO(
                                                            240, 3, 20, 0.0),
                                                      ),
                                              ),
                                              Divider(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                height: 2,
                                              )
                                            ],
                                          ),
                                        ));
                                ;
                              } else if (snapshot.hasError) {
                                return Center(child: Text(tr('no_internet')));
                              }
                              // By default, show a loading spinner.
                              return Center(child: CircularProgressIndicator());
                            },
                          )),
                    )));
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 5,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.expand_less,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                    Icon(
                      Icons.expand_more,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                  ],
                ),
                flex: 1,
              ),
              Expanded(
                child: Text(
                  _filter_by_type.isEmpty
                      ? tr('choose_service')
                      : _filter_by_type,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: _filter_by_type.isEmpty
                          ? Colors.grey.withOpacity(0.4)
                          : Colors.black),
                ),
                flex: 5,
              ),
              SizedBox(
                width: 20,
                height: 55,
              ),
            ],
          )),
    );
  }

  Widget cityCategoryCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 1,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () {
            if (_filter_by_government.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${tr('choose_city')}")));
            } else {
              showDialog(
                context: context,
                builder: (context) => Center(
                  child: CircularProgressIndicator(),
                ),
              );
              List<Governorates> citiesSource = [];
              List<Governorates> filterCities = [];
              fetchCities(context, _governmentId.toString()).then((response) {
                citiesSource.addAll(response!.governorates!);
                filterCities.addAll(response.governorates!);
                Navigator.pop(context);

                return showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return StatefulBuilder(builder: (context, setState) {
                        return Padding(
                            padding: EdgeInsets.all(50),
                            child: Material(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: <Widget>[
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Container(
                                      child: Card(
                                        elevation: 0.5,
                                        color: Colors.white,
                                        margin: EdgeInsets.only(
                                            left: 20, right: 20),
                                        shape: Border(
                                            bottom: BorderSide(
                                                color: Colors.grey
                                                    .withOpacity(0.2),
                                                width: 1)),
                                        child: TextField(
                                          textAlign: TextAlign.center,
                                          enabled: true,
                                          cursorColor: Colors.red,
                                          onChanged: (val) {
                                            setState(() {
                                              filterCities.clear();
                                              for (int i = 0;
                                                  i < citiesSource.length;
                                                  i++) {
                                                if (citiesSource[i]
                                                    .name!
                                                    .contains(val)) {
                                                  filterCities
                                                      .add(citiesSource[i]);
                                                }
                                              }
                                            });
                                          },
                                          maxLength: 250,
                                          decoration: InputDecoration(
                                              border: InputBorder.none,
                                              hintText: tr('search'),
                                              counterText: ""),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      child: ListTile(
                                        title: Text(tr('city_district'),
                                            style: TextStyle(
                                                fontSize: 15,
                                                color: Colors.grey)),
                                        onTap: () {
                                          setState(() {
                                            _filter_by_city = "";
                                            _filter_by_city_id = "";
                                            _cityId = -1;
                                            Navigator.pop(context);
                                          });
                                        },
                                        enabled: true,
                                      ),
                                    ),
                                    Container(
                                        padding: EdgeInsets.only(
                                            left: 20, right: 20),
                                        child: new ListView.builder(
                                            shrinkWrap: true,
                                            physics: ClampingScrollPhysics(),
                                            itemCount: filterCities.length,
                                            itemBuilder:
                                                (BuildContext buildContext,
                                                    int index) {
                                              return new Container(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    ListTile(
                                                      contentPadding:
                                                          EdgeInsets.all(0.0),
                                                      title: Text(
                                                        filterCities[index]
                                                            .name!,
                                                        textAlign:
                                                            TextAlign.right,
                                                        style: TextStyle(
                                                            fontSize: 15,
                                                            color:
                                                                Colors.black),
                                                      ),
                                                      leading: _cityId ==
                                                              filterCities[
                                                                      index]
                                                                  .id
                                                          ? Icon(
                                                              Icons.check,
                                                              color: Color
                                                                  .fromRGBO(
                                                                      240,
                                                                      3,
                                                                      20,
                                                                      1.0),
                                                            )
                                                          : Icon(
                                                              Icons.check,
                                                              color: Color
                                                                  .fromRGBO(
                                                                      240,
                                                                      3,
                                                                      20,
                                                                      0.0),
                                                            ),
                                                      onTap: () {
                                                        setState(() {
                                                          _filter_by_city =
                                                              filterCities[
                                                                      index]
                                                                  .name!;
                                                          _filter_by_city_id =
                                                              "&city_id=${filterCities[index].id}";
                                                          _cityId =
                                                              filterCities[
                                                                      index]
                                                                  .id;
                                                          Navigator.pop(
                                                              context);
                                                        });
                                                      },
                                                    ),
                                                    Divider(
                                                      color: Colors.grey
                                                          .withOpacity(0.5),
                                                      height: 2,
                                                    )
                                                  ],
                                                ),
                                              );
                                            }))
                                  ],
                                ),
                              ),
                            ));
                      });
                    });
              }).then((_) {
                Navigator.pushNamed(context, '/BlankPage');
              });
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 5,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.expand_less,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                    Icon(
                      Icons.expand_more,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                  ],
                ),
                flex: 1,
              ),
              Expanded(
                child: Text(
                  _filter_by_city.isEmpty
                      ? tr('city_district')
                      : _filter_by_city,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: _filter_by_city.isEmpty
                          ? Colors.grey.withOpacity(0.4)
                          : Colors.black),
                ),
                flex: 5,
              ),
              SizedBox(
                width: 20,
                height: 55,
              ),
            ],
          )),
    );
  }

  Widget governmentCategoryCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 1,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () {
            showDialog(
                context: context,
                builder: (BuildContext context) => Padding(
                    padding: EdgeInsets.all(50),
                    child: Material(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white,
                      child: Container(
                          padding: EdgeInsets.all(20),
                          child: FutureBuilder<EgyptGovernoratesModelAPI?>(
                            future: fetchGovernment(context),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                snapshot.data!.governorates!.insert(
                                    0,
                                    Governorates(
                                        name: "",
                                        id: snapshot
                                                .data!.governorates!.length +
                                            1));
                                return new ListView.builder(
                                    addAutomaticKeepAlives: true,
                                    shrinkWrap: true,
                                    physics: ClampingScrollPhysics(),
                                    itemCount:
                                        snapshot.data!.governorates!.length,
                                    itemBuilder: (BuildContext buildContext,
                                            int index) =>
                                        new Container(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              ListTile(
                                                onTap: () {
                                                  if (snapshot
                                                          .data!
                                                          .governorates!
                                                          .length ==
                                                      snapshot
                                                          .data!
                                                          .governorates![index]
                                                          .id) {
                                                    setState(() {
                                                      _filter_by_government =
                                                          "";
                                                      _filter_by_government_id =
                                                          "";
                                                      _governmentId = snapshot
                                                          .data!
                                                          .governorates![index]
                                                          .id;
                                                      _filter_by_city = "";
                                                      _filter_by_city_id = "";
                                                      _cityId = -1;
                                                      Navigator.pop(context);
                                                    });
                                                  } else {
                                                    setState(() {
                                                      _filter_by_government =
                                                          snapshot
                                                              .data!
                                                              .governorates![
                                                                  index]
                                                              .name!;
                                                      _filter_by_government_id =
                                                          "&governorate_id=${snapshot.data!.governorates![index].id}";
                                                      _governmentId = snapshot
                                                          .data!
                                                          .governorates![index]
                                                          .id;
                                                      _filter_by_city = "";
                                                      _filter_by_city_id = "";
                                                      _cityId = -1;
                                                      print(_governmentId);
                                                      Navigator.pop(context);
                                                    });
                                                  }
                                                },
                                                contentPadding:
                                                    EdgeInsets.all(0.0),
                                                title: snapshot
                                                            .data!
                                                            .governorates!
                                                            .length ==
                                                        snapshot
                                                            .data!
                                                            .governorates![
                                                                index]
                                                            .id
                                                    ? Text(
                                                        tr('all_governments'),
                                                        style: TextStyle(
                                                            fontSize: 15,
                                                            color: Colors.grey))
                                                    : Text(
                                                        snapshot
                                                            .data!
                                                            .governorates![
                                                                index]
                                                            .name!,
                                                        style: TextStyle(
                                                            fontSize: 15,
                                                            color:
                                                                Colors.black),
                                                      ),
                                                leading: _governmentId ==
                                                        snapshot
                                                            .data!
                                                            .governorates![
                                                                index]
                                                            .id
                                                    ? Icon(
                                                        Icons.check,
                                                        color: Color.fromRGBO(
                                                            240, 3, 20, 1.0),
                                                      )
                                                    : Icon(
                                                        Icons.check,
                                                        color: Color.fromRGBO(
                                                            240, 3, 20, 0.0),
                                                      ),
                                              ),
                                              Divider(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                height: 2,
                                              )
                                            ],
                                          ),
                                        ));
                                ;
                              } else if (snapshot.hasError) {
                                return Center(child: Text(tr('error')));
                              }
                              // By default, show a loading spinner.
                              return Center(child: CircularProgressIndicator());
                            },
                          )),
                    )));
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 5,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.expand_less,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                    Icon(
                      Icons.expand_more,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                  ],
                ),
                flex: 1,
              ),
              Expanded(
                child: Text(
                  _filter_by_government.isEmpty
                      ? tr('all_governments')
                      : _filter_by_government,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: _filter_by_government.isEmpty
                          ? Colors.grey.withOpacity(0.4)
                          : Colors.black),
                ),
                flex: 5,
              ),
              SizedBox(
                width: 20,
                height: 55,
              ),
            ],
          )),
    );
  }

  Widget cardNetwork(
      String id,
      String providerType,
      String providerName,
      String address,
      String lat,
      String lang,
      String phone,
      String detailsAddress,
      String branchPhone) {
    return Card(
      elevation: 1,
      color: Color.fromRGBO(215, 215, 215, 1.0),
      margin: EdgeInsets.all(10),
      child: Container(
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.only(left: 20, right: 20),
              color: Colors.black.withOpacity(0.8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    providerType,
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Divider(
                    height: 1,
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    providerName,
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            detailsAddress.toString().contains("null")
                ? Container()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Container(
                          margin: EdgeInsets.only(left: 20, right: 20),
                          child: Text(
                            detailsAddress.toString(),
                            style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: 14),
                          )),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                          margin: EdgeInsets.only(left: 10, right: 10),
                          child: Divider(
                            height: 2,
                            color: Colors.grey.withOpacity(0.5),
                          )),
                    ],
                  ),
            SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                lat == "" && lang == ""
                    ? Container()
                    : Expanded(
                        flex: 1,
                        child: InkWell(
                          child: Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      Container(
                                        child: Icon(
                                          Icons.pin_drop,
                                          color: Colors.white,
                                        ),
                                        padding: EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color.fromRGBO(
                                                240, 3, 20, 1.0)),
                                      ),
                                      SizedBox(
                                        height: 5,
                                      ),
                                      Text(
                                        tr('directions_map'),
                                        style: TextStyle(
                                            color:
                                                Color.fromRGBO(240, 3, 20, 1.0),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onTap: () {
                            openMap("$lat,$lang");
                          },
                        ),
                      ),

                SizedBox(
                  height: 10,
                ),

                phone.toString().contains("null") &&
                        branchPhone.toString().contains("null")
                    ? Container()
                    : Expanded(
                        flex: 1,
                        child: Container(
                          padding: EdgeInsets.only(left: 20, right: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              InkWell(
                                child: Container(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      Container(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: <Widget>[
                                            Container(
                                              child: Icon(
                                                Icons.call,
                                                color: Colors.white,
                                              ),
                                              padding: EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Color.fromRGBO(
                                                      240, 3, 20, 1.0)),
                                            ),
                                            SizedBox(
                                              height: 5,
                                            ),
                                            Text(
                                              tr('call'),
                                              style: TextStyle(
                                                  color: Color.fromRGBO(
                                                      240, 3, 20, 1.0),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14),
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                onTap: () async {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return Container(
                                          margin: EdgeInsets.only(
                                              left: 20,
                                              right: 20,
                                              top: MediaQuery.of(context)
                                                      .size
                                                      .height /
                                                  3,
                                              bottom: MediaQuery.of(context)
                                                      .size
                                                      .height /
                                                  3),
                                          child: Material(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: Container(
                                                margin: EdgeInsets.all(20),
                                                child: SingleChildScrollView(
                                                  child: Center(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: <Widget>[
                                                        branchPhone
                                                                .toString()
                                                                .contains(
                                                                    "null")
                                                            ? Container()
                                                            : ListTile(
                                                                trailing:
                                                                    Container(
                                                                  child: Icon(
                                                                    Icons.call,
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                  padding:
                                                                      EdgeInsets
                                                                          .all(
                                                                              8),
                                                                  decoration: BoxDecoration(
                                                                      shape: BoxShape
                                                                          .circle,
                                                                      color: Color.fromRGBO(
                                                                          240,
                                                                          3,
                                                                          20,
                                                                          1.0)),
                                                                ),
                                                                title: Text(
                                                                  tr('mobile'),
                                                                  style: TextStyle(
                                                                      color: Color.fromRGBO(
                                                                          240,
                                                                          3,
                                                                          20,
                                                                          1.0),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          14),
                                                                ),
                                                                subtitle: Text(
                                                                    branchPhone),
                                                                onTap:
                                                                    () async {
                                                                  await launch(
                                                                      "tel://$branchPhone");
                                                                },
                                                              ),
                                                        Divider(
                                                          height: 1,
                                                          color: Colors.grey
                                                              .withOpacity(0.5),
                                                        ),
                                                        phone
                                                                .toString()
                                                                .contains(
                                                                    "null")
                                                            ? Container()
                                                            : ListTile(
                                                                trailing:
                                                                    Container(
                                                                  child: Icon(
                                                                    Icons
                                                                        .whatshot,
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                  padding:
                                                                      EdgeInsets
                                                                          .all(
                                                                              8),
                                                                  decoration: BoxDecoration(
                                                                      shape: BoxShape
                                                                          .circle,
                                                                      color: Color.fromRGBO(
                                                                          240,
                                                                          3,
                                                                          20,
                                                                          1.0)),
                                                                ),
                                                                title: Text(
                                                                  tr('hotline'),
                                                                  style: TextStyle(
                                                                      color: Color.fromRGBO(
                                                                          240,
                                                                          3,
                                                                          20,
                                                                          1.0),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          14),
                                                                ),
                                                                subtitle:
                                                                    Text(phone),
                                                                onTap:
                                                                    () async {
                                                                  await launch(
                                                                      "tel://$phone");
                                                                },
                                                              ),
                                                        Divider(
                                                          height: 1,
                                                          color: Colors.grey
                                                              .withOpacity(0.5),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )),
                                          ),
                                        );
                                      });
                                  // await launch("tel://${phone}");
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

//                branchPhone.toString().contains("null") ? Container() :
//                Expanded(
//                  flex: 1,
//                  child: Container(
//                    padding: EdgeInsets.only(left: 20 , right: 20),
//                    child: Row(
//                      mainAxisAlignment: MainAxisAlignment.center,
//                      crossAxisAlignment: CrossAxisAlignment.center,
//                      textDirection: TextDirection.rtl,
//                      children: <Widget>[
//                        InkWell(
//                          child : Container(
//                            child: Row(
//                              mainAxisAlignment: MainAxisAlignment.start,
//                              crossAxisAlignment: CrossAxisAlignment.center,
//                              textDirection: TextDirection.rtl,
//                              children: <Widget>[
//                                Container(
//                                  child:Column(
//                                    mainAxisAlignment: MainAxisAlignment.center,
//                                    crossAxisAlignment: CrossAxisAlignment.center,
//                                    children: <Widget>[
//                                      Container(
//                                        child: Icon(Icons.call , color: Colors.white,) ,
//                                        padding: EdgeInsets.all(8),
//                                        decoration: BoxDecoration(shape: BoxShape.circle , color: Color.fromRGBO(240,3,20 , 1.0)),
//                                      ),
//                                      SizedBox(height: 5,),
//                                      Text(AppLocalizations.of(context).tr('call') , style: TextStyle(color: Color.fromRGBO(240,3,20 , 1.0) , fontWeight: FontWeight.bold , fontSize: 14),)                                  ],
//                                  ),
//                                  padding: EdgeInsets.all(9),
//                                ),
//                              ],
//                            ),
//                          ),onTap: ()async{
//                          await launch("tel://${branchPhone}");
//                        },
//                        ),
//                      ],
//                    ),
//                  ),
//                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget noData() {
    if (countList.length == 0) {
      return Center(
        child: Text(tr('no_results')),
      );
    } else {
      return IncrementallyLoadingListView(
          addAutomaticKeepAlives: true,
          primary: true,
          addRepaintBoundaries: true,
          hasMore: () {
            if (countList.length == total) {
              return false;
            } else {
              return true;
            }
          },
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          itemCount: () => countList.length,
          loadMore: () async {
            await fetchNetwork(nextPageUrl, context).then((resonse) {
              setState(() {
                countList.addAll(resonse!.branches!.data!);
                total = resonse.branches!.total!;
                nextPageUrl = resonse.branches!.nextPageUrl!.replaceAll(
                        "http://34.65.101.253/api/v1/patients/", "") +
                    "&query=${_search}${_filter_by_government}${_filter_by_city_id}${_filter_by_type_id}&limit=15";
                finalPageUrl = resonse.branches!.lastPageUrl!.replaceAll(
                        "http://34.65.101.253/api/v1/patients/", "") +
                    "&query=${_search}${_filter_by_government}${_filter_by_city_id}${_filter_by_type_id}&limit=15";
              });
            });
            print(nextPageUrl);
            print(finalPageUrl);
          },
          itemBuilder: (context, index) {
            return Container(
              child: cardNetwork(
                  countList[index].id.toString(),
                  Localizations.localeOf(context).languageCode == "ar"
                      ? countList[index]
                          .sprovider!
                          .sproviderCategory!
                          .name!
                          .ar
                          .toString()
                      : countList[index]
                          .sprovider!
                          .sproviderCategory!
                          .name!
                          .en
                          .toString(),
                  '${Localizations.localeOf(context).languageCode == "ar" ? countList[index].sprovider!.name!.ar : countList[index].sprovider!.name!.en} - ${Localizations.localeOf(context).languageCode == "ar" ? countList[index].name!.ar : countList[index].name!.en}',
                  countList[index].map!,
                  countList[index].lat.toString(),
                  countList[index].lang.toString(),
                  countList[index].sprovider!.hotline!.isNotEmpty
                      ? countList[index].sprovider!.hotline!
                      : countList[index].contactPhone!,
                  countList[index].address!,
                  countList[index].branchPhone!),
            );
          });
    }
  }

  static openMap(String map) async {
    String googleUrl = 'https://www.google.com/maps/search/?api=1&query=$map';
    if (await canLaunch(googleUrl)) {
      await launch(googleUrl);
    } else {
      throw 'Could not open the map.';
    }
  }
}

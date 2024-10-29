import 'dart:async';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/ChooseDrugsProviderFromMap.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/EditingDrugsPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/EditingDrugsWithoutProvidersPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:easy_listview_l7/easy_listview_l7.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:directapp/UTILs/CommonWidget.dart';

class MedicinePage extends StatefulWidget {
  const MedicinePage({Key? key}) : super(key: key);

  @override
  _MedicinePageState createState() => _MedicinePageState();
}

class _MedicinePageState extends State<MedicinePage> {
  int _counter = 0;
  List<DrugsData> drugList = [];
  List<DrugsData> checkedList = [];
  bool hasNextPage = true;
  late ScrollController _controller;
  String nextPage = "";
  bool loadMore = true;
  String query = "";
  String _code = "";
  double payAmount = 0.0;
  double grossPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();

    createUrl().then((url) {
      setState(() {
        nextPage = url;
        print(url);
      });
      getDrugs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      floatingActionButton: SizedBox(
        width: MediaQuery.of(context).size.width / 1.1,
        height: MediaQuery.of(context).size.height / 14,
        child: FloatingActionButton.extended(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          elevation: 2,
          onPressed: () {
            if (checkedList.isNotEmpty) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => EditingDrugsWithoutProvidersPage(
                    items: checkedList,
                    payAmount: payAmount,
                    grossPrice: grossPrice,
                  ),
                ),
              );
            }
          },
          label: Container(
            width: MediaQuery.of(context).size.width / 1.1,
            height: MediaQuery.of(context).size.height / 14,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.0),
              gradient: LinearGradient(
                colors: [
                  Color.fromRGBO(240, 3, 20, 0.5),
                  Colors.redAccent[200]!,
                ],
                begin: const FractionalOffset(0.5, 0.0),
                end: const FractionalOffset(0.0, 0.9),
                stops: [0.0, 1.0],
                tileMode: TileMode.clamp,
              ),
            ),
            child: Stack(
              children: <Widget>[
                Center(
                  child: Text(
                    checkedList.isEmpty ? tr('no_items_select') : tr('confirm'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment(
                      Localizations.localeOf(context).languageCode == "ar"
                          ? 0.9
                          : -0.9,
                      0),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.fromRGBO(255, 117, 117, 1.0),
                    ),
                    child: Text(
                      "$_counter",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(tr('drugs')),
        backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: const Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(25),
            topLeft: Radius.circular(25),
          ),
        ),
        padding: const EdgeInsets.only(left: 20, right: 20),
        child: EasyListView(
          physics: const BouncingScrollPhysics(),
          controller: _controller,
          headerBuilder: headerBuilder,
          itemCount: drugList.length,
          scrollbarEnable: false,
          itemBuilder: (context, index) {
            return drugList.isEmpty
                ? Text(tr('no_data'))
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      medicineWidget(
                        context,
                        drugList,
                        index,
                        () {
                          setState(() {
                            drugList[index].add = !drugList[index].add;
                            if (drugList[index].add) {
                              checkedList.add(drugList[index]);
                              payAmount += double.parse(drugList[index].net!);
                              grossPrice +=
                                  double.parse(drugList[index].gross!);
                              _counter++;
                            } else {
                              checkedList.remove(drugList[index]);
                              payAmount -= double.parse(drugList[index].net!);
                              grossPrice -=
                                  double.parse(drugList[index].gross!);
                              _counter--;
                            }
                          });
                        },
                      ),
                    ],
                  );
          },
          loadMore: loadMore,
          onLoadMore: getDrugs,
        ),
      ),
    );
  }

  Widget headerBuilder(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        const SizedBox(height: 25),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          elevation: 0,
          color: Colors.white,
          shape: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.3),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            children: <Widget>[
              Expanded(flex: 4, child: codeCard()),
              Expanded(flex: 1, child: goButton()),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Future<void> getDrugs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var response = await getAllDrugs(context, nextPage);
    setState(() {
      drugList.addAll(response.services!.data!);
      nextPage =
          "${response.services!.nextPageUrl}&api_token=${prefs.getString('api_token')}&per_page=10$query";
      loadMore = response.services!.nextPageUrl != null;
    });
  }

  Future<String> createUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return '${END_POINT_API}/store/getAllDrugsList?api_token=${prefs.getString('api_token')}&per_page=10$query';
  }

  Widget codeCard() {
    return TextField(
      onChanged: (val) => _code = val,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
      maxLines: 1,
      cursorColor: Colors.red,
      decoration: InputDecoration(
        border: InputBorder.none,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        hintText: tr('search_by_medicine_name'),
      ),
    );
  }

  Widget goButton() {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () async {
        FocusScope.of(context).unfocus();
        if (_code.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("${tr('write_something_to_search')}")));
        } else {
          query = "&query=$_code";
          drugList.clear();
          createUrl().then((url) {
            setState(() {
              nextPage = url;
              print(url);
            });
            getDrugs();
          });
        }
      },
      borderRadius: BorderRadius.circular(50),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
          color: Colors.red,
        ),
        child: const Center(
          child: Icon(Icons.search, color: Colors.white),
        ),
      ),
    );
  }
}

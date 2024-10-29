import 'dart:async';
import 'package:directapp/Model/AddressProvider.dart';
import 'package:directapp/UI/Address/FilterCitiesWidget.dart';
import 'package:directapp/UI/Address/FilterDistrictWidget.dart';
import 'package:directapp/UTILs/APIs.dart';

import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddAddressPage extends StatefulWidget {
  AddAddressPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _AddAddressPageState createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  TextEditingController _street = TextEditingController();
  TextEditingController _district = TextEditingController();
  TextEditingController _city = TextEditingController();
  TextEditingController _building = TextEditingController();
  TextEditingController _apartment = TextEditingController();
  TextEditingController _floor = TextEditingController();

  late AddressProvider addressProvider;

  @override
  void initState() {
    getaddress(context);
  }

  @override
  void dispose() {
    // TODO: implement dispose

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    addressProvider = Provider.of<AddressProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacementNamed(context, "/Edit_Profile_Page");
        return true; // Ensure proper Future<bool> return type
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.black),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: addressProvider.getOriginalCitites().isEmpty
                ? Container(
                height: MediaQuery.of(context).size.height / 1.5,
                child: Center(child: CircularProgressIndicator()))
                : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                 tr('add_address'),
                  style: TextStyle(
                      fontSize: 25,
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 25),
                cityCard(),
                SizedBox(height: 25),
                districtCard(),
                SizedBox(height: 16),
                streetCard(),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: buildingCard(), flex: 1),
                    SizedBox(width: 10),
                    Expanded(child: apartmentCard(), flex: 1),
                    SizedBox(width: 10),
                    Expanded(child: floorCard(), flex: 1),
                  ],
                ),
                SizedBox(height: 25),
                Center(
                  child: TextButton(
                    onPressed: () async {
                      SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                      final String? apiToken = prefs.getString("api_token");

                      if (_apartment.text.isEmpty ||
                          addressProvider.getDistrictId().toString().isEmpty ||
                          _building.text.isEmpty ||
                          _floor.text.isEmpty ||
                          addressProvider.getCityId().toString().isEmpty ||
                          _street.text.isEmpty ||
                          addressProvider.getGovernmentId().toString().isEmpty) {
                        // Replace Toast with Snackbar
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(tr('please_fill_all_data')),
                        ));
                      } else {
                        // Show loading indicator
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => Center(
                            child: CircularProgressIndicator(),
                          ),
                        );

                        await addAddressEndPoint(
                          api_token: apiToken!,
                          apartment_number: _apartment.text,
                          area_id: addressProvider.getDistrictId(),
                          building_number: _building.text,
                          floor_number: _floor.text,
                          city_id: addressProvider.getCityId(),
                          context: context,
                          street: _street.text,
                          governorate_id: addressProvider.getGovernmentId(),
                        ).then((_) {
                          // Close the dialog after completion
                          Navigator.pop(context);
                        });
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(7),
                      width: MediaQuery.of(context).size.width,
                      child: Center(
                        child: Text(
                       tr('save'),
                          style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Future<Null> showCitiesDialog(context, TextEditingController type) {
    return showDialog(
        context: context,
        builder: (context) {
          return FilterCitiesWidget(
            type: type,
            lang: Localizations.localeOf(context).languageCode,
            district: _district,
          );
        },
        useRootNavigator: false);
  }

  Future<Null> showDistrictsDialog(context, TextEditingController type) {
    return showDialog(
        context: context,
        builder: (context) {
          return FilterDistrictWidget(
            city: addressProvider.getCityId() - 1,
            lang: Localizations.localeOf(context).languageCode,
            type: type,
          );
        });
  }

  Widget cityCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.grey.withOpacity(0.07),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.07),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: InkWell(
        onTap: () {
          addressProvider.resetCitiesList();
          showCitiesDialog(
            context,
            _city,
          );
        },
        child: TextField(
          controller: _city,
          minLines: 1,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          maxLines: 1,
          enabled: false,
          decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.only(left: 15, top: 12, bottom: 12, right: 15),
              hintText:tr('city'),
              hintStyle: TextStyle(color: Colors.grey)),
        ),
      ),
    );
  }

  Widget districtCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.grey.withOpacity(0.07),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.07),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: InkWell(
        onTap: () {
          addressProvider.resetCitiesList();

          if (addressProvider.getCityId() == null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr("please_check_city"))));
          } else {
            showDistrictsDialog(context, _district);
          }
        },
        child: TextField(
          controller: _district,
          enabled: false,
          minLines: 1,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          maxLines: 1,
          keyboardType:
              TextInputType.numberWithOptions(decimal: false, signed: false),
          decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.only(left: 15, top: 12, bottom: 12, right: 15),
              hintText: tr('district'),
              hintStyle: TextStyle(color: Colors.grey)),
        ),
      ),
    );
  }

  Widget streetCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.grey.withOpacity(0.07),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.07),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: TextField(
        controller: _street,
        minLines: 1,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        maxLines: 1,
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 15, top: 12, bottom: 12, right: 15),
            hintText:tr('street'),
            hintStyle: TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget buildingCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.grey.withOpacity(0.07),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.07),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: TextField(
        controller: _building,
        minLines: 1,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        keyboardType:
            TextInputType.numberWithOptions(decimal: false, signed: false),
        maxLines: 1,
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 15, top: 12, bottom: 12, right: 15),
            hintText:tr('building'),
            hintStyle: TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget apartmentCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.grey.withOpacity(0.07),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.07),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: TextField(
        controller: _apartment,
        minLines: 1,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        maxLines: 1,
        keyboardType:
            TextInputType.numberWithOptions(decimal: false, signed: false),
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 15, top: 12, bottom: 12, right: 15),
            hintText: tr('apartment'),
            hintStyle: TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget floorCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.grey.withOpacity(0.07),
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.07),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: TextField(
        controller: _floor,
        minLines: 1,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        maxLines: 1,
        keyboardType:
            TextInputType.numberWithOptions(decimal: false, signed: false),
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 15, top: 12, bottom: 12, right: 15),
            hintText:tr('floor'),
            hintStyle: TextStyle(color: Colors.grey)),
      ),
    );
  }

  Future getaddress(BuildContext context) async {
    Timer(Duration(milliseconds: 500), () {
      addressProvider.fetchCitiesList();
    });
  }
}

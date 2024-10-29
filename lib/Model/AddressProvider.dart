import 'dart:async';

import 'package:directapp/UI/Address/AddressModel.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CitiesModel.dart';
import 'package:flutter/material.dart';

class AddressProvider with ChangeNotifier {
  var _citiesList = [] ;
  List _originalCitites = [] ;

  List<AddressModel>? _AddedAddressList = null ;
  dynamic _cityId  ;
  dynamic _districtId  ;
  dynamic _governmentId  ;


  getCitiesList() => _citiesList;
  getOriginalCitites() => _originalCitites;
  getCityId() => _cityId;
  getDistrictId() => _districtId;
  getGovernmentId() => _governmentId;
  getAddedAddressList() => _AddedAddressList;




  void fetchCitiesList() async {

    _originalCitites = await getCities();
    _citiesList = _originalCitites;
    notifyListeners();
  }

  void resetCitiesList() async {
    _citiesList = _originalCitites;
    notifyListeners();
  }


  void setAddAddressList(List<AddressModel> addedAddress) async{
    _AddedAddressList = addedAddress;
    notifyListeners();
  }

  void filterDistrictList(String search , String lang , cityId ) async{
    print(search);
    print(_citiesList[cityId]['areas'].length);
    print(_originalCitites[cityId]['areas'].length);
    if(lang == "ar"){
      _citiesList[cityId]['areas'] = _citiesList[cityId]['areas'].where((district) {
        return district['name']['ar'].toString().toUpperCase().startsWith(
            '${search.toUpperCase()}');
      }).toList();
    }else {

      _citiesList[cityId]['areas'] = _citiesList[cityId]['areas'].where((district) {

        print(district['name']['en']);
        return district['name']['en'].toString().toUpperCase().startsWith(
            '${search.toUpperCase()}');
      }).toList();
    }

//
//    if(lang == "ar"){
//      _citiesList[cityId]['areas'] = _citiesList[cityId]['areas'].where((district) {
//        print(district['name']['ar']);
//        return district['name']['ar'].toString().toUpperCase().startsWith(
//            '${search.toUpperCase()}');
//      }).toList();
//    }else {
//      _citiesList[cityId]['areas'] = _citiesList[cityId]['areas'].where((district) {
//        print(district['name']['en']);
//        return district['name']['en'].toString().toUpperCase().startsWith(
//            '${search.toUpperCase()}');
//      }).toList();
//    }
    notifyListeners();
  }

  void filterCitiesList(String search , String lang) async{
    _citiesList = _originalCitites;

    if(lang == "ar"){
      _citiesList = _citiesList.where((city) {
        return city['name']['ar'].toString().toUpperCase().startsWith(
            '${search.toUpperCase()}');
      }).toList();
    }else {
      _citiesList = _citiesList.where((city) {
        return city['name']['en'].toString().toUpperCase().startsWith(
            '${search.toUpperCase()}');
      }).toList();
    }
    notifyListeners();
  }


  void setCityId(dynamic cityId){
    _cityId = cityId;
    notifyListeners();
  }


  void setDistrictId(dynamic district){
    _districtId = district;
    notifyListeners();
  }

  void setGovernmentsId( government){
    print(government);
    _governmentId = government;
    notifyListeners();
  }

}




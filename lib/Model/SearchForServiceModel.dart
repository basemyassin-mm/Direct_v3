
import 'package:directapp/UTILs/SearchForServiceModelAPI.dart';
import 'package:flutter/material.dart';

class SearchForServiceModel with ChangeNotifier {
  String _query = "" ;
  List<Results> _searchList = [];
  bool _noData = false;
  bool _loading = true;
  bool _clicked = false;
  String _type = "";
  String _id = "";

  getQuery() => _query;
  getSearchList() => _searchList;
  getNoData() => _noData;
  getLoading() => _loading;
  getClicked() => _clicked;
  getType() => _type;
  getId() => _id;

  void changeStateQuery(String value){
    _query = value;
    notifyListeners();
  }


  void changeStateNoData(bool value){
    _noData = value;
    notifyListeners();
  }

  void changeStateType(String value){
    _type = value;
    notifyListeners();
  }

  void changeStateId(String value){
    _id = value;
    notifyListeners();
  }

  void changeStateClicked(bool value){
    _clicked = value;
    notifyListeners();
  }

  void changeStateLoading(bool value){
    _loading = value;
    notifyListeners();
  }

  void changeStateSearchLis(List<Results> value){
    _searchList.addAll(value);
    notifyListeners();
  }

  void deleteSearchLis(){
    _searchList.clear();
    notifyListeners();
  }



}




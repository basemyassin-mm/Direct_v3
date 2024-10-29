import 'package:directapp/UTILs/GetAvailableServiceProviderModel.dart';
import 'package:flutter/material.dart';

class AvailableProvidersModel with ChangeNotifier {
  dynamic _netIncome = 0.0 ;
  dynamic _gross = 0.0 ;
  dynamic _save = 0.0 ;
  String _name = "";
  List<Result> _availableProvidersList =  [];



  getNetIncome() => _netIncome;
  getGross() => _gross;
  getSave() => _save;
  getName() => _name;
  getAvailableProvidersList() => _availableProvidersList;


  void changeNetIncome(dynamic value){
    _netIncome = value;
    notifyListeners();
  }


  void changeStateGross(dynamic value){
    _gross = value;
    notifyListeners();
  }

  void changeStateSave(dynamic value){
    _save = value;
    notifyListeners();
  }

  void changeStateName(String value){
    _name = value;
    notifyListeners();
  }


  void changeStateAvailableProvidersList(List<Result> value){
    _availableProvidersList.addAll(value);
    notifyListeners();
  }


  void deleteAvailableProvidersList(){
    _availableProvidersList.clear();
    notifyListeners();
  }

}




import 'dart:async';

import 'package:flutter/material.dart';

class MapModel with ChangeNotifier {
  String _filter_by_type = "" ;
  String _filter_by_type_id = "";
  String _serviceId = "";
  bool _loading = true;


  getType() => _filter_by_type;
  getTypeId() => _filter_by_type_id;
  getServiceId() => _serviceId;
  getLoading() => _loading;



  void changeType (String type){
    _filter_by_type = type;
    notifyListeners();
  }

  void changeTypeId (String typeId ){
    _filter_by_type_id = typeId;
    notifyListeners();
  }



  void changeServiceId (String serviceId ){
    _serviceId = serviceId;
    notifyListeners();
  }





}




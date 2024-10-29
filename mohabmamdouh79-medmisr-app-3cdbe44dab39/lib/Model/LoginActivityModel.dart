import 'dart:async';

import 'package:flutter/material.dart';

class LoginActivityModel with ChangeNotifier {
  bool _emailText = true ;
  bool _passText = true ;

  getEmailShow() => _emailText;
  getPassShow() => _passText;



  void changeStateEmailNotValid(bool value){
    _emailText = value;
    notifyListeners();
  }
  void changeStatePassNotValid(bool value){
    _passText = value;
    notifyListeners();
  }

}




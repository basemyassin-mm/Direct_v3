import 'dart:async';

import 'package:flutter/material.dart';

class PasswordModel with ChangeNotifier {
  bool _obscureText = true ;

   getobscureShow() => _obscureText;



  void toggel(){
    _obscureText = !_obscureText;
    notifyListeners();
  }
}




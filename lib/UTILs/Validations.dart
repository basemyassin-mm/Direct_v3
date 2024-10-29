import 'package:flutter/material.dart';

bool phoneNumberValidate(String value){

  int counter = 0;
  if(value.isNotEmpty) {
    int size = value.length;

    if(size == 11){
      for(int i=0;i<size;i++) {
        if(int.tryParse(value[i]) != null && int.parse(value[i]) <= 9 && int.parse(value[i]) >= 0) {
          counter++;
        }
      }
      if(counter == size) {
        return true;
      }
    }
  }
  return false; // Explicitly return false if any of the conditions are not met
}

bool emailValidate(String value)
{
  if(value.isNotEmpty && isEmail(value)==true)
    return true;
  else
    return false;
}


bool isEmail(String em) {

  String p = r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';

  RegExp regExp = new RegExp(p);

  return regExp.hasMatch(em);
}
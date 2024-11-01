import 'dart:async';
import 'dart:convert';
import 'package:directapp/UI/AddPhoneAndVerifyIt.dart';
import 'package:directapp/UI/HomePage.dart';
import 'package:directapp/UI/LoginScreen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'APIs.dart';

Future checkLogin(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  if (prefs.getString('Login') == null || (prefs.getString('Login')?.contains("false") ?? false)) {
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AddPhoneAndVerifyIt(),
        ),
      );
    });
  } else {
    Timer(Duration(seconds: 3), () {
       Navigator.pushReplacement(
         context,
         MaterialPageRoute(
           builder: (context) => HomePage(api_token: prefs.getString('api_token') ?? ''),
         ),
       );
    });
  }
}

void signupState(BuildContext context, _phone, _password, _name, String firebaseUserToken) {
  EasyLoading.show(status: tr('loading'));
  signupEndPoint(context, _phone, _password, _name, firebaseUserToken).then((response) async {
    if (response.statusCode.toString().contains("200") == true) {
      FToast fToast = FToast();
      fToast.init(context);
      fToast.showToast(
        child: Text(tr('registration_successful')),
        toastDuration: Duration(seconds: 3),
      );
      Timer(Duration(seconds: 1), () async {
        getDataFromShredPref(response);
        print(json.decode(response.body)['api_token']);
        EasyLoading.dismiss();
         Navigator.pushReplacement(
           context,
           MaterialPageRoute(
             builder: (context) => HomePage(),
           ),
         );
      });
    } else {
      print(response.body);
      EasyLoading.dismiss();
    }
  });
}

Future<String> getApiToken() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('api_token') ?? '';
}

void networkState(BuildContext context, _phone, _password, String firebaseUserToken) {
  EasyLoading.show(status: tr('loading'));
  loginEndPoint(context, _phone, _password, firebaseUserToken).then((response) async {
    if (response.statusCode.toString().contains("200") == true) {
      print("this is net api :${response.body}");
      await getDataFromShredPref(response);
      EasyLoading.dismiss();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(),
        ),
      );
    } else if (response.statusCode.toString().contains("401") == true) {
      logoutWhenHasMultiLogin(context);
      print(response.statusCode);
    } else {
      print(response.statusCode);
      print(response);
      FToast fToast = FToast();
      fToast.init(context);
      EasyLoading.dismiss();
      fToast.showToast(
        child: Text(json.decode(response.body)['message']),
        toastDuration: Duration(seconds: 3),
      );
    }
  });
}

Future<void> getDataFromShredPref(response) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('Login', "true");
  await prefs.setString("api_token", json.decode(response.body)['api_token']);
  await prefs.setString("fawry_save_card_url", json.decode(response.body)['user']['fawry_save_card_url']);
  await prefs.setString("balance", json.decode(response.body)['user']['balance_value'].toString());
  await prefs.setString("card_number", json.decode(response.body)['user']['mobile']);
}


Future logoutWhenHasMultiLogin(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.setString("Login", "false").then((_) {
    FToast fToast = FToast();
    fToast.init(context);
    fToast.showToast(
      child: Text("لقد قام أحد أخر بالدخول علي حسابك تأكد عليك تسجيل دخولك من جديد"),
      toastDuration: Duration(seconds: 3),
    );
    Navigator.of(context).pushNamedAndRemoveUntil('/Splash_Screen_Page', (Route<dynamic> route) => false);
  });
}

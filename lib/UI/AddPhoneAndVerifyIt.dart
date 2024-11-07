import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/FacebookAppEvents.dart';
import 'package:directapp/Model/PasswordModel.dart';
import 'package:directapp/UI/LoginScreen.dart';
import 'package:directapp/UI/SignupPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:directapp/UTILs/Validations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class AddPhoneAndVerifyIt extends StatefulWidget {
  final String? title; // Made nullable

  AddPhoneAndVerifyIt({Key? key, this.title}) : super(key: key); // Null safety for key and title

  @override
  _AddPhoneAndVerifyItState createState() => _AddPhoneAndVerifyItState();
}

class _AddPhoneAndVerifyItState extends State<AddPhoneAndVerifyIt> {
  TextEditingController _phoneController = TextEditingController();
  bool showFloatingAction = true;
  bool loading = false;
  double _width = 0.0;
  String verifyWidget = "";
  bool disableMobile = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: showFloatingAction
          ? FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () {
          if (_phoneController.text.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('add_valid_phone')));
          } else {
            setState(() {
              _width = MediaQuery.of(context).size.width;
              loading = true;
              validateMobileEndPoint(context, _phoneController.text)
                  .then((response) {
                if (response!.statusCode == 200) {
                  setState(() {
                    showFloatingAction = false;
                    loading = false;
                    verifyWidget = "SHOWLOGIN";
                    disableMobile = !disableMobile;
                  });
                } else {
                  setState(() {
                    showFloatingAction = false;
                    loading = false;
                    verifyWidget = "SIGNUP";
                    disableMobile = !disableMobile;
                  });
                }
              });
            });
          }
        },
        child: loading ?  CircularProgressIndicator(backgroundColor: Colors.white,) : Icon(Icons.arrow_forward,color: Colors.white,),
      )
          : Container(),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(height: 50),
              Image.asset('assets/logo.png', height: 150, width: 150),
              SizedBox(height: 20),
              Text(
                tr('welcome'),
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 30),
              phoneCard(),
              SizedBox(height: 20),
              if (verifyWidget == "SHOWLOGIN")
                AnimatedContainer(
                  child: LoginPage(phone: _phoneController.text),
                  width: _width,
                  duration: Duration(milliseconds: 500),
                  curve: Curves.bounceOut,
                )
              else if (verifyWidget == "SIGNUP")
                AnimatedContainer(
                  child: SignupPage(phone: _phoneController.text),
                  width: _width,
                  duration: Duration(milliseconds: 500),
                  curve: Curves.bounceOut,
                )
              else
                Container(),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget phoneCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(width: 10),
          Text(
            "🇪🇬  ",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          SizedBox(width: 10),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 5),
            child: Container(
              width: 2,
              height: 50,
              color: Colors.grey.withOpacity(0.1),
            ),
          ),
          SizedBox(width: 20, height: 55),
          Expanded(
            child: TextField(
              controller: _phoneController,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              ],
              maxLength: 11,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              enabled: disableMobile,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: tr('mobile'),
                counterText: "",
              ),
            ),
          ),
          disableMobile == true
              ? Container()
              : InkWell(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.edit, size: 20, color: Colors.black),
            ),
            onTap: () {
              setState(() {
                disableMobile = !disableMobile;
                showFloatingAction = true;
                verifyWidget = "";
              });
            },
          )
        ],
      ),
    );
  }

//  Widget verifyCodeCard(){
//    return  Container(
//        child: Column(
//          mainAxisAlignment: MainAxisAlignment.start,
//          crossAxisAlignment: CrossAxisAlignment.start,
//          children: <Widget>[
//
//            Container(child: Text("${AppLocalizations.of(context).tr('enter_code') }", style: TextStyle(fontSize: 16 , color: Colors.black ),) , padding: EdgeInsets.only(left: 10 , right: 10),),
//            SizedBox(height: 10,),
//            Center(child: pinCodeCard()),
//            SizedBox(height: 20,),
//            resendCode ? Container(
//              child: InkWell(
//                child: RichText(
//                  text: TextSpan(
//                    text: "${AppLocalizations.of(context).tr('not_received_code')} ",
//                    style: TextStyle(color: Colors.black , fontFamily: "DroidKufi" , fontSize: 15),
//                    children:<TextSpan>[
//                      TextSpan(text: "${AppLocalizations.of(context).tr('resend')}",style: TextStyle(color: Colors.red , decoration: TextDecoration.underline,)),
//                    ],
//                  ),
//                ),
//                onTap: (){
//                  sendCode(_phone , context );
//                  setState(() {
//                      resendCode = false;
//                 });
//                },
//
//              ),
//              padding: EdgeInsets.only(left: 10 , right: 10),
//            ) : Countdown(
//              duration: Duration(minutes: 2 ),
//              builder: (context , remain){
//                return Text("${remain.inMinutes} : ${remain.inSeconds}");
//              },
//              onFinish: (){
//                   setState(() {
//                     resendCode = true;
//                   });
//              },
//              )
//          ],
//        )
//    );
//  }



//  Widget pinCodeCard(){
//    return    Card(
//      elevation: 7,
//      clipBehavior: Clip.antiAlias,
//      shape: RoundedRectangleBorder(
//        borderRadius: BorderRadius.circular(8.0),
//      ),
//      child: Container(
//        width: 350,
//        padding: EdgeInsets.only(left: 20, right: 20 , bottom: 20, top: 5),
//        child: PinCodeTextField(
//          length: 6,
//          obsecureText: false,
//          animationType: AnimationType.scale,
//          shape: PinCodeFieldShape.underline,
//          textStyle: TextStyle(color: Colors.black , fontSize: 22 , fontWeight: FontWeight.bold),
//          borderWidth: 1.5,
//          activeColor: Colors.red,
//          selectedColor:Colors.red,
//          inactiveColor: Colors.grey,
//          textInputType: TextInputType.number,
//          animationDuration: Duration(milliseconds: 300),
//          fieldHeight: 50,
//          fieldWidth: 40,
//          onCompleted: (code){
//
//            signInWithPhoneNumber(code , _verifyId , context);
//          },
//          onChanged: (value){},
//        ),
//      ),
//    );
//
//
//  }
//
//  void sendCode(phone , context) async {
//    print(phone);
//    final PhoneVerificationCompleted verificationCompleted = (AuthCredential phoneAuthCredential) {
//      _auth.signInWithCredential(phoneAuthCredential);
//      print("kk" + phoneAuthCredential.toString());
//
//
//    };
//
//    final PhoneVerificationFailed verificationFailed = (AuthException authException) {
//      print(authException.message);
//
//      Toast.show("${AppLocalizations.of(context).tr('phone_not_valid')}", context);
//    };
//
//    final PhoneCodeSent codeSent = (String verificationId, [int forceResendingToken]) async {
//
//      setState(() {
//        _verifyId = verificationId;
//        print(_verifyId);
//
//
//
//        Toast.show("${AppLocalizations.of(context).tr('code_send')}", context);
//      });
//
//    };
//
//    final PhoneCodeAutoRetrievalTimeout codeAutoRetrievalTimeout = (String verificationId) {
//      setState(() {
//        _verifyId = verificationId;
//        //Toast.show("${AppLocalizations.of(context).tr('code_send')}", context);
//        print(_verifyId);
//
//      });
//    };
//
//    await _auth.verifyPhoneNumber(
//        phoneNumber: "+20$phone",
//        timeout: const Duration(seconds: 5),
//        verificationCompleted: verificationCompleted,
//        verificationFailed: verificationFailed,
//        codeSent: codeSent,
//        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout);
//
//  }
//
//
//  void signInWithPhoneNumber(code ,_verifiedId , context ) async {
//    try {
//
//      final AuthCredential credential = PhoneAuthProvider.getCredential(
//        verificationId: _verifiedId,
//        smsCode: code,
//      );
//      final FirebaseUser user = (await _auth.signInWithCredential(credential))
//          .user;
//      final FirebaseUser currentUser = await _auth.currentUser();
//      assert(user.uid == currentUser.uid);
//      if (user != null) {
//       // Navigator.pop(context);
//        setState(() {
//          codeIsValid = true;
//          verifyWidget = "";
//        });
//
//
//      } else {
//       // Navigator.pop(context);
//       // code_is_not_valid
//        Toast.show("${AppLocalizations.of(context).tr('code_not_valid')}", context);
//
//      }
//    }catch(error){
//      print(error.toString());
//      //Navigator.pop(context);
//    //  code_is_not_valid
//      Toast.show("${AppLocalizations.of(context).tr('code_not_valid')}", context);
//
//    }
//  }

  String replaceArabicNumber(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const farsi = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(farsi[i], english[i]);
    }

    return input;
  }
}

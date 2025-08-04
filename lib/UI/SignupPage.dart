import 'package:directapp/Model/PasswordModel.dart';
import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:directapp/UTILs/Validations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';

class SignupPage extends StatefulWidget {
  SignupPage({Key? key, this.phone}) : super(key: key);
  final String? phone;

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  var _name;
  String _password = '';

  String firebaseUserToken = "";
  bool acceptPolicyAndConditions = false;
  FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  @override
  void initState() {
    _firebaseMessaging.getToken().then((_token) {
      setState(() {
        firebaseUserToken = _token!;
      });
    });
    EasyLoading.init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        nameCard(),
        SizedBox(
          height: 20,
        ),

        passwordCard(),
        SizedBox(
          height: 20,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Checkbox(
                value: acceptPolicyAndConditions,
                activeColor: Colors.red,
                onChanged: (accept) {
                  setState(() {
                    acceptPolicyAndConditions = accept!;
                  });
                }),
            Text(
              tr('accepted'),
            ),
            InkWell(
              child: Text(
                tr('condition'),
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                _launchURL("https://www.medmisr.com/terms.html");
              },
            ),
            SizedBox(
              width: 5,
            ),
            InkWell(
              child: Text(
                tr('policy'),
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                _launchURL("https://www.medmisr.com/Policy.html");
              },
            ),
          ],
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          child: Center(
            child: Container(
                height: 55,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.0),
                    color: Color.fromRGBO(240, 3, 20, 1.0)),
                child: Center(
                  child: Text(
                    tr('register'),
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )),
          ),
          onTap: () async {
            debugPrint(
                "the name is : $_name +  your password is $_password your phone ${widget.phone}");
            print(_name.trim());

            if (_name.toString().isEmpty == true) {
              toastification.show(
                context: context,
                alignment: Alignment.center,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                showIcon: true,
                icon: Icon(
                  CupertinoIcons.exclamationmark,
                  color: Colors.white,
                ),
                style: ToastificationStyle.flat,
                type: ToastificationType.error,
                description: Text(
                  "${tr('check_name')}",
                ),
                autoCloseDuration: const Duration(seconds: 5),
              );
            } else if (_name.toString().split(" ").length < 3) {
              toastification.show(
                context: context,
                alignment: Alignment.center,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                showIcon: true,
                style: ToastificationStyle.flat,
                type: ToastificationType.error,
                padding: EdgeInsets.all(0),
                icon: Icon(
                  CupertinoIcons.exclamationmark,
                  color: Colors.white,
                ),
                title: Wrap(
                  spacing: double.infinity,
                  children: [
                    Text(
                      "${tr('check_fullname')}",
                      softWrap: true,
                    ),
                  ],
                ),
                autoCloseDuration: const Duration(seconds: 5),
              );
              print(_name.toString().split(" ").length);
            } else if (phoneNumberValidate(widget.phone!) == false) {
              toastification.show(
                context: context,
                alignment: Alignment.center,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                showIcon: true,
                icon: Icon(
                  CupertinoIcons.exclamationmark,
                  color: Colors.white,
                ),
                title: Text("${tr('check_mobile')}"),
                autoCloseDuration: const Duration(seconds: 5),
              );
            } else if (_password.isEmpty || _password.length < 8) {
              toastification.show(
                context: context,
                alignment: Alignment.center,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                showIcon: true,
                icon: Icon(
                  CupertinoIcons.exclamationmark,
                  color: Colors.white,
                ),
                title: Text("${tr('check_password')}"),
                description: Text(
                  "${tr('isValidPass')}",
                  style: TextStyle(color: Colors.white38.withOpacity(0.8)),
                ),
                autoCloseDuration: const Duration(seconds: 5),
              );
            } else if (acceptPolicyAndConditions == false) {
              toastification.show(
                alignment: Alignment.center,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                showIcon: true,
                icon: Icon(
                  CupertinoIcons.exclamationmark,
                  color: Colors.white,
                ),
                context: context,
                title: Text("${tr('confirm_policy_conditions')}"),
                autoCloseDuration: const Duration(seconds: 5),
              );
            } else {
              try {
                signupState(
                    context, widget.phone, _password, _name, firebaseUserToken);
              } catch (e) {
                toastification.show(
                  context: context,
                  title: Text("${tr('check_password')}"),
                  autoCloseDuration: const Duration(seconds: 5),
                );
              }
            }
          },
          borderRadius: BorderRadius.circular(10),
        ),
        SizedBox(
          height: 20,
        ),
        // InkWell(
        //     highlightColor: Colors.transparent,
        //     splashColor: Colors.transparent,
        //     onTap: (){
        //       Navigator.pushReplacementNamed(context, '/LoginPage');
        //     },
        //     child: Container(
        //       padding: EdgeInsets.only(left: 10 , right:10 ),
        //       margin: EdgeInsets.only(left: 10 , right: 10),
        //       width: MediaQuery.of(context).size.width,
        //       height: 45,
        //       decoration: BoxDecoration(borderRadius: BorderRadius.circular(15.0) , color: Colors.grey.withOpacity(0.1)),
        //       child: Row(
        //         mainAxisAlignment: MainAxisAlignment.center,
        //         crossAxisAlignment: CrossAxisAlignment.center,
        //         children: <Widget>[
        //           Text(AppLocalizations.of(context).tr('already_have_account') , style: TextStyle(color: Colors.black , fontSize: 15 , fontWeight: FontWeight.bold), overflow: TextOverflow.clip,),
        //         ],
        //       ),
        //     )
        // ),
      ],
    );
  }

  Widget nameCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: TextField(
        onChanged: (val) {
          _name = val;
        },
        minLines: 1,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        maxLines: 1,
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 20, top: 15, bottom: 15, right: 20),
            hintText: tr('full_name')),
      ),
    );
  }

  Widget passwordCard() {
    var passwordModel = Provider.of<PasswordModel>(context);
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 5,
            height: 45,
          ),
          Expanded(
            child: TextField(
              onChanged: (val) {
                _password = val;
              },
              obscureText: passwordModel.getobscureShow(),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.only(left: 20, top: 15, bottom: 15, right: 20),
                hintText: tr('password'),
              ),
            ),
            flex: 5,
          ),
          Expanded(
            child: InkWell(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Text(
                passwordModel.getobscureShow() ? tr('show') : tr('hide'),
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                ),
              ),
              onTap: () {
                passwordModel.toggel();
              },
            ),
            flex: 1,
          ),
          SizedBox(
            width: 5,
          )
        ],
      ),
    );
  }

  _launchURL(String link) async {
    String url = '$link';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}

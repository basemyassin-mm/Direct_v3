import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/FacebookAppEvents.dart';
import 'package:directapp/Model/PasswordModel.dart';
import 'package:directapp/UI/ForgetPassword/AddMobile.dart';
import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:directapp/UTILs/Fawry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  LoginPage({Key? key, this.phone}) : super(key: key);

  final String? phone;

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _password = '';

  String firebaseUserToken = "";
  FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  @override
  void initState() {
    // TODO: implement initState
    _firebaseMessaging.getToken().then((_token) {
      setState(() {
        firebaseUserToken = _token!;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        passwordCard(),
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
                    tr('login'),
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )),
          ),
          onTap: () async {
            if (_password.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('check_password'))),
              );
            } else {
              try {
                var connectivityResult = await Connectivity().checkConnectivity();
                print("Connectivity Result: $connectivityResult");  // Log the result

                // Check for internet connection using a real HTTP request
                bool hasInternet = await checkInternetConnection();

                if (hasInternet) {
                  // Fetch Firebase Messaging token
                  String? _token = await _firebaseMessaging.getToken();
                  setState(() {
                    firebaseUserToken = _token ?? "";  // Ensure token is not null
                  });

                  print("Firebase Token: $_token");

                  // Call the network function assuming it processes login
                  networkState(context, widget.phone, _password, firebaseUserToken);
                } else {
                  // Show "No Internet" message if HTTP request failed
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr('no_internet'))),
                  );
                  print("No internet connection despite WiFi");
                }
              } catch (e) {
                // Handle errors during internet check or Firebase token fetching
                print("Error during connectivity check or Firebase token fetch: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            }
          },


          borderRadius: BorderRadius.circular(10),
        ),
        SizedBox(
          height: 20,
        ),
        InkWell(
          child: Text(tr('not_remember_password')),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddMobile(),
              ),
            );
          },
        ),
      ],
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
}

Future<bool> checkInternetConnection() async {
  try {
    // Make a lightweight GET request to a known website (Google or another stable server)
    final result = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts/1'));

    // Check if the response status code is OK (200)
    if (result.statusCode == 200) {
      print("Internet connection available");
      return true;  // Internet is accessible
    } else {
      print("No internet access. Status Code: ${result.statusCode}");
      return false;  // Server reachable, but response is not OK
    }
  } catch (e) {
    print("Error while checking internet connection: $e");
    return false;  // No internet connection or request failed
  }
}



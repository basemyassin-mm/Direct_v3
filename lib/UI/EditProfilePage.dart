import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/UI/Address/AddressPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
class EditProfilePage extends StatefulWidget {
  EditProfilePage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  String _date = "";
  String _gender = "";

  List<String>? values;
  bool noConnection = false;
  String firebaseUserToken = "";
  FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  var _emailController = TextEditingController();
  var _firstnameController = TextEditingController();
  var _midnameController = TextEditingController();
  var _lastnameController = TextEditingController();
  bool loading = true;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _firebaseMessaging.getToken().then((_token) {
      setState(() {
        firebaseUserToken = _token!;
      });
    });
    checkInternet();
  }

  @override
  Widget build(BuildContext context) {
    values = [tr('male'), tr('female')];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
            backgroundColor: Colors.white,
            body: Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                centerTitle: true,
                title: Text(tr('edit_profile')),
                backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
                bottom: TabBar(
                  indicatorColor: Colors.white,
                  tabs: [
                    Tab(
                      icon: Icon(Icons.business),
                      text: "${tr('Address')}",
                    ),
                    Tab(
                      icon: Icon(Icons.person),
                      text: "${tr('edit_profile')}",
                    ),
                  ],
                ),
              ),
              body: TabBarView(
                children: [
                  AddressPage(),
                  userProfileWidget(),
                ],
              ),
            )),
      ),
    );
  }

  Widget userProfileWidget() {
    return SingleChildScrollView(
      child: noConnection == true
          ? Container(
              height: MediaQuery.of(context).size.height,
              child: Center(child: Text(tr('no_internet'))))
          : loading == true
              ? Container(
                  height: MediaQuery.of(context).size.height,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ))
              : Container(
                  margin: EdgeInsets.only(left: 25, right: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        tr('first_name'),
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      firstnameCard(),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        tr('second_name'),
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      midnameCard(),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        tr('last_name'),
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      lastnameCard(),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        tr('email'),
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      emailCard(),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        tr('date'),
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      dateCard(),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        tr('gender'),
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      gender_Card(),
                      SizedBox(
                        height: 30,
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: InkWell(
                              child: Center(
                                child: Container(
                                    height: 50,
                                    width: MediaQuery.of(context).size.width,
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(15.0),
                                        color: Color.fromRGBO(240, 3, 20, 1.0)),
                                    child: Center(
                                      child: Text(
                                        tr('save'),
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 18),
                                      ),
                                    )),
                              ),
                              onTap: () async {
                                if (_firstnameController.text.isEmpty == true) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text("${'check_first_name'}")),
                                  );
                                } else if (_lastnameController.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text("${'check_last_name'}")),
                                  );
                                } else {
                                  print(_gender);
                                  var connectivityResult = await (Connectivity()
                                      .checkConnectivity());
                                  if (connectivityResult ==
                                      ConnectivityResult.mobile) {
                                    showDialog(
                                      context: context,
                                      builder: (context) => Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                    SharedPreferences prefs =
                                        await SharedPreferences.getInstance();

                                    updateEndPoint(
                                            context,
                                            prefs.getString('api_token')!,
                                            _firstnameController.text,
                                            _lastnameController.text,
                                            _midnameController.text,
                                            _emailController.text,
                                            _date,
                                            _gender.contains('ذكر') ? "m" : "f",
                                            firebaseUserToken)
                                        .then((response) {
                                      if (response!.statusCode
                                              .toString()
                                              .contains("200") ==
                                          true) {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'send_successfully'}")));

                                        Navigator.of(context)
                                            .pushNamedAndRemoveUntil(
                                                '/HomePage',
                                                (Route<dynamic> route) =>
                                                false);
                                      } else {

                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'send_failed'}")));
                                      }
                                    });
                                  } else if (connectivityResult ==
                                      ConnectivityResult.wifi) {
                                    showDialog(
                                      context: context,
                                      builder: (context) => Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                    SharedPreferences prefs =
                                        await SharedPreferences.getInstance();
                                    updateEndPoint(
                                            context,
                                            prefs.getString('api_token')!,
                                            _firstnameController.text,
                                            _lastnameController.text,
                                            _midnameController.text,
                                            _emailController.text,
                                            _date,
                                            _gender.contains(
                                                    tr('male'))
                                                ? "m"
                                                : "f",
                                            firebaseUserToken)
                                        .then((response) {
                                      if (response!.statusCode
                                              .toString()
                                              .contains("200") ==
                                          true) {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'send_successfully'}")));

                                        Navigator.of(context)
                                            .pushNamedAndRemoveUntil(
                                                '/HomePage',
                                                (Route<dynamic> route) =>
                                                    false);
                                      } else {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'send_failed'}")));


                                      }
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'no_internet'}")));
                                  }
                                }
                              },
                              borderRadius: BorderRadius.circular(10),
                            ),
                            flex: 1,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: InkWell(
                              child: Center(
                                child: Container(
                                    height: 50,
                                    width: MediaQuery.of(context).size.width,
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(15.0),
                                        color: Colors.grey.withOpacity(0.8)),
                                    child: Center(
                                      child: Text(
                                        tr('cancel'),
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 18),
                                      ),
                                    )),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                              },
                              borderRadius: BorderRadius.circular(10),
                            ),
                            flex: 1,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget firstnameCard() {
    return Container(
      child: Card(
        margin: EdgeInsets.all(0.0),
        elevation: 0,
        color: Colors.white,
        shape: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: EdgeInsets.only(left: 10, right: 10),
          child: TextFormField(
            controller: _firstnameController,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            maxLines: 1,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(left: 20, top: 15, bottom: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget midnameCard() {
    return Container(
      child: Card(
        margin: EdgeInsets.all(0.0),
        elevation: 0,
        color: Colors.white,
        shape: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: EdgeInsets.only(left: 10, right: 10),
          child: TextFormField(
            controller: _midnameController,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            maxLines: 1,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(left: 20, top: 15, bottom: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget lastnameCard() {
    return Container(
      child: Card(
        margin: EdgeInsets.all(0.0),
        elevation: 0,
        color: Colors.white,
        shape: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: EdgeInsets.only(left: 10, right: 10),
          child: TextFormField(
            controller: _lastnameController,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            maxLines: 1,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(left: 20, top: 15, bottom: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget emailCard() {
    return Container(
      child: Card(
        margin: EdgeInsets.all(0.0),
        elevation: 0,
        color: Colors.white,
        shape: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: EdgeInsets.only(left: 10, right: 10),
          child: TextFormField(
            controller: _emailController,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            keyboardType: TextInputType.emailAddress,
            maxLines: 1,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(left: 20, top: 15, bottom: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget dateCard() {
    return InkWell(
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Card(
          margin: EdgeInsets.all(0.0),
          elevation: 0,
          color: Colors.white,
          shape: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.grey.withOpacity(0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10)),
          child: Container(
            margin: EdgeInsets.only(left: 20, top: 15, bottom: 15),
            padding: EdgeInsets.only(left: 10, right: 10),
            child: Text(
              _date == null || _date.isEmpty ? "dd/mm/yyyy" : _date,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      onTap: () async {
        _selectDate(context);
      },
    );
  }
  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    try {
      // Show the date picker and await for a selection
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2015, 8),
        lastDate: DateTime(2101),
      );

      // If the user picks a date and it's different from the current selection, update the state
      if (picked != null && picked != selectedDate) {
        setState(() {
          selectedDate = picked;
          _date = '${picked.day} / ${picked.month} / ${picked.year} ';
        });
      }
    } catch (e) {
      // Handle any errors that might occur
      print('Error picking date: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking date: $e')),
      );
    }
  }


  Widget gender_Card() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0.2,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () {
            showDialog(
                context: context,
                builder: (BuildContext context) => Padding(
                    padding: EdgeInsets.all(50),
                    child: Material(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white,
                      child: Container(
                        padding: EdgeInsets.all(20),
                        child: new ListView.builder(
                            itemCount: values!.length,
                            itemBuilder: (BuildContext buildContext,
                                    int index) =>
                                new InkWell(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        values![index],
                                        style: TextStyle(
                                            fontSize: 15, color: Colors.black),
                                      ),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      Center(
                                          child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        height: 1,
                                        child: Container(
                                          color: Colors.grey.withOpacity(0.3),
                                        ),
                                      )),
                                      SizedBox(
                                        height: 10,
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    setState(() {
                                      _gender = values![index];
                                      Navigator.pop(context);
                                    });
                                  },
                                  highlightColor: Colors.transparent,
                                  splashColor: Colors.transparent,
                                )),
                      ),
                    )));
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 15,
              ),
              Expanded(
                child: Text(
                  _gender == null || _gender.isEmpty ? "النوع" : _gender,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: _gender == null || _gender.isEmpty
                          ? Colors.grey.withOpacity(0.4)
                          : Colors.black),
                ),
                flex: 5,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.expand_less,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                    Icon(
                      Icons.expand_more,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                  ],
                ),
                flex: 1,
              ),
              SizedBox(
                width: 10,
                height: 55,
              ),
            ],
          )),
    );
  }

  Future getInfo() async {
    // TODO: implement initState
    SharedPreferences prefs = await SharedPreferences.getInstance();

    infoEndPoint(context, prefs.getString('api_token')!, firebaseUserToken)
        .then((response) {
      if (response!.statusCode.toString().contains("200") == true) {
        print(json.decode(response.body)['user']['gender']);
        setState(() {
          loading = false;
          _gender = json
                  .decode(response.body)['user']['gender']
                  .toString()
                  .contains("m")
              ? _gender = tr('male')
              : _gender = tr('female');
          _date = json.decode(response.body)['user']['birthdate'] == null
              ? ""
              : json.decode(response.body)['user']['birthdate'];
          _firstnameController.text =
              json.decode(response.body)['user']['fname'];
          _midnameController.text = json.decode(response.body)['user']['mname'];
          _lastnameController.text =
              json.decode(response.body)['user']['lname'];
          _emailController.text = json.decode(response.body)['user']['email'];
        });
      } else if (response.statusCode.toString().contains("401") == true) {
        logoutWhenHasMultiLogin(context);
      } else {
        print(response.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(json.decode(response.body)['message'])));

      }
    });
  }

  void checkInternet() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      print("Connectivity Result: $connectivityResult");
      bool hasInternet = await checkInternetConnection();
      if (hasInternet) {
        setState(() {
          noConnection = false;
        });
        getInfo();
      } else {
        // If not connected to mobile or Wi-Fi, set noConnection to true
        print("Neither mobile data nor Wi-Fi is connected.");
        setState(() {
          noConnection = true;
        });
      }
    } catch (e) {
      // Handle any exceptions, such as SocketException or TimeoutException
      print("Error while checking internet connection: $e");
      setState(() {
        noConnection = true;
      });
    }
  }
  Future<bool> checkInternetConnection() async {
    try {
      // Make a lightweight GET request to a known website (Google or another stable server)
      final result = await http.get(Uri.parse('https://www.google.com'));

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
  Future<bool> _onWillPop() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/HomePage', (Route<dynamic> route) => false);
  return Future.value(true);
  }

}

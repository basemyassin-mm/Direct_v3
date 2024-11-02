import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/Model/NotificationModel.dart';
import 'package:directapp/Model/Testing.dart';
import 'package:directapp/UI/AddPhoneAndVerifyIt.dart';
import 'package:directapp/UI/DeliveryPage.dart';
import 'package:directapp/UI/NotificationPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:directapp/UTILs/Fawry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:flutter/services.dart';
import 'package:badges/badges.dart' as badges;
import 'package:http/http.dart' as http;

Future<dynamic> _myBackgroundMessageHandler(RemoteMessage message) async {
  return Future<void>.value();
}

class HomePage extends StatefulWidget {
  HomePage({Key? key, this.api_token}) : super(key: key);
  final String? api_token;

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //static const platform = const MethodChannel('com.medmisr.direct/payFawry');

  List<Testing> cardsList = [];
  PanelController? panelController;

  List<XFile> images = [];
  String? _error;
  String? image;

  String? fawry_store_card;

  String? name;

  String? code;

  String? balance;

  String? _promoCode;

  bool loading = true;
  bool noConnection = false;
  String firebaseUserToken = "";
  FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      new FlutterLocalNotificationsPlugin();

  String? token;

  @override
  void initState() {
    super.initState();

    // Get the API token
    getApiToken().then((value) {
      token = value.toString();
    });

    // Add cards to the list with a slight delay
    Timer(Duration(seconds: 0), () {
      cardsList.add(Testing(
          icon: "$DOMAIN_URL/fontawsomepng/pills_30_30.png",
          id: 1,
          name: tr('drugs')));
      cardsList.add(Testing(
          icon: "$DOMAIN_URL/fontawsomepng/microscope_30_30.png",
          id: 2,
          name: tr('lab_analysis')));
      cardsList.add(Testing(
          icon: "$DOMAIN_URL/fontawsomepng/x-ray_30_30.png",
          id: 3,
          name: tr('radiology')));
      cardsList.add(Testing(
          icon: "$DOMAIN_URL/fontawsomepng/procedures_30_30.png",
          id: 4,
          name: tr('request_surgery')));
      cardsList.add(Testing(
          icon: "$DOMAIN_URL/fontawsomepng/clinic-medical_30_30.png",
          id: 5,
          name: tr('home_services')));
      cardsList.add(Testing(
          icon: "$DOMAIN_URL/fontawsomepng/clock_30_30.png",
          id: 6,
          name: tr('chronic_medication')));
    });

    // Initialize the panel controller
    panelController = PanelController();

    // Firebase Messaging token and notification setup
    FirebaseMessaging.instance.getToken().then((String? _token) {
      setState(() {
        firebaseUserToken = _token!;
      });
      checkInternet();

      // Initialize local notifications
      var android = const AndroidInitializationSettings('mipmap/ic_launcher');
      var ios = const DarwinInitializationSettings();
      var platform = InitializationSettings(android: android, iOS: ios);

      flutterLocalNotificationsPlugin.initialize(
        platform,
        onDidReceiveNotificationResponse:
            (NotificationResponse response) async {
          if (response.payload != null) {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationPage()),
            );
          }
        },
      );

      // Handle incoming messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("onMessage: ${message.data}");
        showNotification(message.data);
      });

      // Handle app opened from terminated or background state
      FirebaseMessaging.onMessageOpenedApp
          .listen((RemoteMessage message) async {
        print("onLaunch/onResume: ${message.data}");
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => NotificationPage()),
        );
      });

      // Background message handling (Android)
      FirebaseMessaging.onBackgroundMessage(_myBackgroundMessageHandler);

      // Request notification permissions for iOS
      FirebaseMessaging.instance
          .requestPermission(
        alert: true,
        badge: true,
        sound: true,
      )
          .then((settings) {
        print('User granted permission: ${settings.authorizationStatus}');
      });

      // Handle iOS settings registered event
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        setState(() {
          firebaseUserToken = newToken;
        });
      });

      // Get notification count and update badge
      getNotificationCount(context).then((response) {
        var notificationModel =
            Provider.of<NotificationModel>(context, listen: false);
        notificationModel.changeStateNotificationCount(response);
        if (notificationModel.getNotificationCount() == "0") {
          notificationModel.changeStateShowBadge(false);
        } else {
          notificationModel.changeStateShowBadge(true);
        }
      });
    });
    setState(() {
      getInfo(firebaseUserToken);
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    var notificationModel = Provider.of<NotificationModel>(context);
    var data = context.locale;
    return Scaffold(
      backgroundColor: Color.fromRGBO(250, 0, 0, 1.0),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Color.fromRGBO(250, 0, 0, 1.0),
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
        actions: <Widget>[
          Container(
            margin: EdgeInsets.only(bottom: 10, top: 10, right: 15, left: 15),
            child: InkWell(
              child: badges.Badge(
                badgeContent: Text(
                  '${notificationModel.getNotificationCount() == "0" ? "" : notificationModel.getNotificationCount()}',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
                child: Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 30,
                ),
                badgeStyle: badges.BadgeStyle(
                  badgeColor: notificationModel.getNotificationCount() == "0"
                      ? Colors.transparent
                      : Color.fromRGBO(240, 3, 20, 1.0),
                  elevation: 0,
                ),
                badgeAnimation: badges.BadgeAnimation.scale(),
                showBadge: notificationModel.getShowBadge(),
              ),
              onTap: () {
                Navigator.pushNamed(context, "/NotificationPage");
              },
            ),
          ),
        ],
      ),
      body: noConnection == true
          ? Center(
              child: Text(
                "${tr('no_internet')},iam here body",
              ),
            )
          : loading == true
              ? Center(
                  child: CircularProgressIndicator(
                    backgroundColor: Colors.white,
                  ),
                )
              : RefreshIndicator(

                  onRefresh: () async {
                    // Call getInfo with the token on refresh
                    await getInfo(firebaseUserToken);
                  },
                  child: ListView(
                    children: [
                      Container(
                        child: SingleChildScrollView(
                          physics: NeverScrollableScrollPhysics(),
                          child: Column(
                            children: <Widget>[
                              Stack(
                                children: <Widget>[
                                  Container(
                                    padding: EdgeInsets.only(
                                        bottom:
                                            MediaQuery.of(context).size.height /
                                                9,
                                        top: 20),
                                    decoration: BoxDecoration(
                                      color: Color.fromRGBO(250, 0, 0, 1.0),
                                    ),
                                    child: Center(
                                      child: headerInfoCard(
                                          image!, name!, code!, balance!),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top:
                                            MediaQuery.of(context).size.height /
                                                3.5),
                                    child: Container(
                                        padding: EdgeInsets.only(
                                            left: 15,
                                            right: 15,
                                            top: MediaQuery.of(context)
                                                    .size
                                                    .height /
                                                5.5,
                                            bottom: MediaQuery.of(context)
                                                    .size
                                                    .height /
                                                4),
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(15),
                                                topRight: Radius.circular(15)),
                                            color: Color.fromRGBO(
                                                247, 247, 247, 1.0)),
                                        child: serviceCard(cardsList)),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top:
                                            MediaQuery.of(context).size.height /
                                                5),
                                    child: threeItems(),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top:
                                            MediaQuery.of(context).size.height /
                                                2.5,
                                        left: 20,
                                        right: 20),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        FloatingActionButton.extended(
                                          key: Key("key2"),
                                          heroTag: "key2",
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              new MaterialPageRoute(
                                                builder: (context) =>
                                                    new DeliveryPage(
                                                  title: tr('delivery'),
                                                ),
                                              ),
                                            );
                                          },
                                          elevation: 2,
                                          label: Text(
                                            tr('delivery'),
                                            style: TextStyle(
                                              color: Color.fromRGBO(
                                                  240, 3, 20, 1.0),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          icon: Icon(
                                            Icons.directions_bike,
                                            color:
                                                Color.fromRGBO(240, 3, 20, 1.0),
                                          ),
                                          backgroundColor: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      //here want to add data!
      drawer: drawerWidget(data),
    );
  }

  Widget drawerWidget(data) {
    return Drawer(
      child: ListView(
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            child: Center(
              child: Image.asset(
                "assets/logo.png",
                height: 120,
                width: 120,
              ),
            ),
          ),
          ListTile(
            trailing: Icon(
              Icons.content_paste,
              color: Colors.grey.withOpacity(0.7),
            ),
            title: Text(
              tr('medical_history'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            onTap: () async {
              if (token == "null") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              } else {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/Medical_history_Page');
              }
            },
          ),
          ListTile(
            trailing: Icon(
              Icons.assignment,
              color: Colors.grey.withOpacity(0.8),
            ),
            title: Text(
              tr('medical_analysis_radiology'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            onTap: () {
              if (token == "null") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              } else {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/AllServicesPage');
              }
            },
          ),
          Divider(
            color: Colors.grey.withOpacity(0.3),
          ),
          ListTile(
            title: Text(
              tr('edit_profile'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            trailing: Icon(
              Icons.settings,
              color: Colors.grey.withOpacity(0.7),
            ),
            onTap: () {
              if (token == "null") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              } else {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/Edit_Profile_Page');
              }
            },
          ),
          ListTile(
            trailing: Icon(
              Icons.security,
              color: Colors.grey.withOpacity(0.7),
            ),
            title: Text(
              tr('change_password'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            onTap: () {
              if (token == "null") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              } else {
                Navigator.pushNamed(context, "/ResetPasswordPage");
              }
            },
          ),
          Divider(
            color: Colors.grey.withOpacity(0.3),
          ),
          ListTile(
            title: Text(
              tr('add_promocode'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            trailing: Icon(
              Icons.card_giftcard,
              color: Colors.grey.withOpacity(0.7),
            ),
            onTap: () {
              if (token == "null") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              } else {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isDismissible: false,
                  // Similar to dismissOnTap: false
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20.0)),
                  ),
                  backgroundColor: Colors.white,
                  // Similar to color: Colors.white
                  builder: (context) {
                    return SizedBox(
                      height: 300, // Adjust height as needed
                      child: promocCodeCard(), // Your custom widget
                    );
                  },
                );
              }
            },
          ),
          Divider(
            color: Colors.grey.withOpacity(0.2),
          ),
          ListTile(
            trailing: Icon(
              Icons.info,
              color: Colors.grey.withOpacity(0.7),
            ),
            title: Text(
              tr('about_us'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/About_us_Page');
            },
          ),
          ListTile(
            trailing: Icon(
              Icons.call,
              color: Colors.grey.withOpacity(0.8),
            ),
            title: Text(
              tr('contact_us'),
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/Contact_us_Page');
            },
          ),
          token == "null"
              ? SizedBox()
              : ListTile(
                  trailing: Icon(
                    Icons.exit_to_app,
                    color: Colors.grey.withOpacity(0.7),
                  ),
                  title: Text(
                    tr('logout'),
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold),
                  ),
                  onTap: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    logout(context).then((response) {
                      prefs.setString("Login", "false").then((_) {
                        Navigator.pop(context);
                        Navigator.of(context).pushNamedAndRemoveUntil(
                            '/Splash_Screen_Page',
                            (Route<dynamic> route) => false);
                      });
                    });
                  },
                ),
          Container(
            alignment: Alignment.topRight,
            child: Localizations.localeOf(context).languageCode == "ar"
                ? ListTile(
                    trailing: Icon(
                      Icons.language,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                    title: Text(
                      "English",
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.withOpacity(0.7)),
                    ),
                    onTap: () {
                      this.setState(() {
                        context.setLocale(Locale("en", "US"));
                        print(Localizations.localeOf(context).languageCode);
                        Navigator.of(context).pushNamedAndRemoveUntil(
                            '/Splash_Screen_Page',
                            (Route<dynamic> route) => false);
                      });
                    },
                  )
                : ListTile(
                    trailing: Icon(
                      Icons.language,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                    title: Text(
                      "عربي",
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.withOpacity(0.7)),
                    ),
                    onTap: () {
                      this.setState(() {
                        context.setLocale(Locale("ar", "DZ"));
                        print(Localizations.localeOf(context).languageCode);
                        Navigator.of(context).pushNamedAndRemoveUntil(
                            '/Splash_Screen_Page',
                            (Route<dynamic> route) => false);
                      });
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget headerInfoCard(
      String _image, String _name, String _code, String _amount) {
    return Container(
      height: MediaQuery.of(context).size.height / 7,
      margin: EdgeInsets.only(left: 15, right: 15),
      padding: EdgeInsets.only(left: 10, right: 10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 7.0,
            spreadRadius: 2.0,
          )
        ],
      ),
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: new BorderRadius.circular(100),
                  child: new Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          color: Colors.white),
                      height: 60,
                      width: 60,
                      child: images.length == 0
                          ? FadeInImage.assetNetwork(
                              placeholder: 'assets/logo.png',
                              image: "$_image",
                              fit: BoxFit.cover,
                            )
                          : addImage()),
                ),
                Positioned(
                    right: 0,
                    child: InkWell(
                      highlightColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      child: Container(
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(100.0)),
                        child: Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                      onTap: () {
                        loadAssets();
                      },
                    )),
              ],
            ),
            SizedBox(
              width: 10,
            ),
            Expanded(
                flex: 1,
                child: Text(
                  _name,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                )),
            SizedBox(
              width: 10,
            ),
            Expanded(
              flex: 1,
              child: InkWell(
                child: Container(
                  padding: EdgeInsets.only(top: 5, bottom: 5),
                  margin: EdgeInsets.only(right: 10, left: 10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Colors.white, width: 1)),
                  child: Text(
                    tr('current_balance') + " \n $_amount EGP  ",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.visible,
                  ),
                ),
                onTap: () {
                  Navigator.pushNamed(context, '/Financial_history_Page');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget threeItems() {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height / 5.8,
      child: Center(
        child: ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          children: <Widget>[
            InkWell(
              child: cardOption(
                  tr('prescription'), Icons.camera_alt, Colors.white),
              onTap: () {
                if (token == "null")
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddPhoneAndVerifyIt(),
                    ),
                  );
                else
                  Navigator.pushNamed(context, '/PatientPendingApprovedPage');
              },
            ),
            SizedBox(
              width: 10,
            ),
            InkWell(
              child: cardOption(
                  tr('add_balance'), Icons.credit_card, Colors.white),
              onTap: () {
                if (token == "null")
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddPhoneAndVerifyIt(),
                    ),
                  );
                else
                  Navigator.pushNamed(context, '/AddAmountPage');
              },
            ),
            SizedBox(
              width: 10,
            ),
            InkWell(
              child:
                  cardOption(tr('medical_network'), Icons.search, Colors.white),
              onTap: () {
                Navigator.pushNamed(context, '/MapPage');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget cardOption(String _text, IconData _icon, Color _color) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
      ),
      child: Card(
        elevation: 4,
        color: _color,
        clipBehavior: Clip.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width / 3.8,
          padding: EdgeInsets.only(right: 10, left: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                height: 5,
              ),
              Icon(
                _icon,
                color: Colors.black,
                size: 25,
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                _text,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black, fontSize: 13),
              ),
              SizedBox(
                height: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget serviceCard(List<Testing> list) {
    return GridView.builder(
      gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
      addAutomaticKeepAlives: true,
      shrinkWrap: true,
      physics: ScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        return InkWell(
          onTap: () {
            if (list[index].id == 1) {
              Navigator.pushNamed(context, "/MedicinePage");
            } else if (list[index].id == 2) {
              Navigator.pushNamed(context, "/ServicesPage");
            } else if (list[index].id == 3) {
              Navigator.pushNamed(context, "/RadiologyPage");
            } else if (list[index].id == 4) {
              if (token == "null")
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              else
                Navigator.pushNamed(context, "/RequestSurgery");
            } else if (list[index].id == 5) {
              if (token == "null")
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              else
                Navigator.pushNamed(context, "/HomeServicesPage");
            } else {
              if (token == "null")
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPhoneAndVerifyIt(),
                  ),
                );
              else
                Navigator.pushNamed(context, "/ChronicMedicationPage");
            }
          },
          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  child: FadeInImage.assetNetwork(
                      placeholder: "assets/logo.png", image: list[index].icon!),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: Colors.grey.withOpacity(0.5), width: 1),
                      shape: BoxShape.circle),
                  padding: EdgeInsets.all(13),
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  list[index].name!,
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1, fontSize: 14),
                )
              ],
            ),
          ),
        );
      },
      itemCount: list.length,
    );
  }

  Widget PublicInfo() {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(
                  flex: 2,
                  child: Text(
                    tr('public_information'),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 20),
                  )),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                "▪ ",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
              Text(
                tr('pick_picture'),
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                "▪ ",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
              Text(
                tr('choose_provider'),
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                "▪ ",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
              Text(
                tr('add_money'),
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                "▪ ",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
              Text(
                tr('finish1'),
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.8),
                    fontSize: 13),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Text(
              tr('finish2'),
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black.withOpacity(0.8),
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> loadAssets() async {
    // Reset the images list
    setState(() {
      images = [];
    });

    List<XFile>? resultList;
    String? error;

    try {
      final ImagePicker _picker = ImagePicker();

      // Allow the user to pick multiple images or take a photo
      resultList = await _picker.pickMultiImage(
        maxHeight: 300,
        maxWidth: 300,
        imageQuality: 50,
      );

      if (resultList == null || resultList.isEmpty) {
        // No images were picked
        return;
      }
    } catch (e) {
      error = e.toString();
    }

    if (!mounted) return;

    setState(() {
      images = resultList!;
      if (error == null) {
        _error = 'No Error Detected';
      } else {
        _error = error;
      }
    });
    sendImage(); // Proceed to send the images
  }

  Widget addImage() {
    return Container(
      child: images.isNotEmpty
          ? Image.file(
              File(images[0].path), // Display the first image selected
              width: 300,
              height: 300,
              fit: BoxFit.cover,
            )
          : Container(), // In case no image is selected
    );
  }

  void sendImage() async {
    showDialog(
      context: context,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    List<List<int>> allDataImage = [];
    List<String> imagesName = [];

    for (int i = 0; i < images.length; i++) {
      File imageFile = File(images[i].path);

      // Read the image as bytes
      Uint8List imageData = await imageFile.readAsBytes();
      allDataImage.add(imageData);
      imagesName.add(images[i].name!); // Name of the image file
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? apiToken = prefs.getString("api_token");

    // Call your API endpoint
    updatePatientImageEndPoint(apiToken!, allDataImage, imagesName)
        .then((response) {
      Navigator.pop(context); // Close the loading dialog
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Send successfully")),
        );
        Timer(Duration(seconds: 1), () {
          Navigator.of(context).pushNamedAndRemoveUntil(
              '/HomePage', (Route<dynamic> route) => false);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Send failed")),
        );
      }
    });
  }

  Future<void> getInfo(firebaseUserToken) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    infoEndPoint(context, prefs.getString("api_token")!, firebaseUserToken)
        .then((response) {
      print(response!.statusCode);
      if (response.statusCode.toString().contains("200")) {
        print(prefs.get("api_token"));
        print("${response.statusCode} this is 1");

        setState(() {
          code = json.decode(response.body)['user']['card_number'];
          name = json.decode(response.body)['user']['full_name'];
          balance =
              json.decode(response.body)['user']['balance_value'].toString();
          image = json.decode(response.body)['user']['image_url'].toString();
          print(image);
          fawry_store_card =
              json.decode(response.body)['user']['fawry_store_card'];
          loading = false;
        });
        print("$code,$name,$balance,$image,$fawry_store_card,$loading");
      } else if (response.statusCode.toString().contains("401") == true) {
        print("${response.statusCode} this is 2");
        logoutWhenHasMultiLogin(context);
        print("iam here 2");

        print("${code},$name,$balance,$image,$fawry_store_card,$loading");
        setState(() {
          loading = false;
        });
      } else {
        print("${code},$name,$balance,$image,$fawry_store_card,$loading");
        print("iam here , get info function");
        setState(() {
          noConnection = true;
          loading = false;
        });
      }
    });
  }

  void checkInternet() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      print("Connectivity Result: $connectivityResult");
      bool hasInternet = await checkInternetConnection();

      if (hasInternet) {
        getInfo(firebaseUserToken);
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
        return true; // Internet is accessible
      } else {
        print("No internet access. Status Code: ${result.statusCode}");
        return false; // Server reachable, but response is not OK
      }
    } catch (e) {
      print("Error while checking internet connection: $e");
      return false; // No internet connection or request failed
    }
  }

  showNotification(Map<String, dynamic> msg) async {
    var notificationModel =
        Provider.of<NotificationModel>(context, listen: false);

    var android = AndroidNotificationDetails(
      'medmisr-direct', // channelId
      'Medmisr Direct', // channelName
      channelDescription: 'Medmisr Direct Notifications',
      // channelDescription
      enableVibration: true,
      channelShowBadge: true,
      playSound: true,
      importance: Importance.high,
      // Specify importance
      priority: Priority.high, // Set priority
    );

    var iOS = DarwinNotificationDetails();
    var platform = NotificationDetails(android: android, iOS: iOS);

    // Show the notification
    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      msg['notification']['title'], // Notification title
      msg['notification']['body'], // Notification body
      platform, // Notification details
      payload: msg['notification']['title'], // Payload data
    );

    // Update the balance and save it to SharedPreferences
    setState(() {
      balance = msg['data']['balance_value'];
      print(balance);
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("balance", msg['data']['balance_value']);

    // Update notification badge
    notificationModel
        .changeStateNotificationCount(msg['data']['notifications_count']);
    if (notificationModel.getNotificationCount() == "0") {
      notificationModel.changeStateShowBadge(false);
    } else {
      notificationModel.changeStateShowBadge(true);
    }

    print(msg['data']['notifications_count']);
  }

  Future onSelectNotification(NotificationResponse response) async {
    String? payload = response.payload;

    if (payload != null) {
      debugPrint('notification payload: $payload');
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NotificationPage()),
    );
  }

  Widget promocCodeCard() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
            padding: EdgeInsets.only(top: 20),
            child: Text(
              tr('add_promocode'),
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            )),
        Container(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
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
            child: TextField(
              onChanged: (val) {
                _promoCode = val;
              },
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(
                      left: 20, top: 20, bottom: 20, right: 20)),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.only(bottom: 20),
          child: InkWell(
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width / 2,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  tr('send'),
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
              ),
            ),
            onTap: () async {
              if (_promoCode!.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${'add_promocode'}")));
              } else {
                showDialog(
                  context: context,
                  builder: (context) => Center(
                    child: CircularProgressIndicator(),
                  ),
                );
                SharedPreferences prefs = await SharedPreferences.getInstance();
                patientAddPromoCode(
                        context, prefs.getString('api_token')!, _promoCode!)
                    .then((response) {
                  if (response.statusCode.toString().contains("200") == true) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  }
                });
              }
            },
          ),
        )
      ],
    );
  }
}

import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../UTILs/APIs.dart';
import '../UTILs/APIsLogic.dart';

class ContactUsPage extends StatefulWidget {
  ContactUsPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _ContactUsPageState createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  String name = "";
  String firebaseUserToken = "";
  Future<void> getInfo(firebaseUserToken) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    infoEndPoint(context, prefs.getString("api_token")!, firebaseUserToken)
        .then((response) {
      print(response!.statusCode);
      if (response.statusCode.toString().contains("200")) {
        print(prefs.get("api_token"));
        print("${response.statusCode} this is 1");

        setState(() {
          name = json.decode(response.body)['user']['full_name'];
        });

      } else if (response.statusCode.toString().contains("401") == true) {
        print("${response.statusCode} this is 2");
        logoutWhenHasMultiLogin(context);
        print("iam here 2");
      } else {
        print("iam here , get info function");
      }
    });
  }
  @override
  void initState() {
    super.initState();
    FirebaseMessaging.instance.getToken().then((String? _token) {
      setState(() {
        firebaseUserToken = _token!;
      });
    });
    getInfo(firebaseUserToken);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(tr('contact_us')),
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        child: ListView(
          padding: EdgeInsets.only(top: 20),
          children: <Widget>[
            ListTile(
              title: Text(
                tr('address'),
                style: TextStyle(fontSize: 20),
              ),
              subtitle: Text(
                "٢٨ شارع مصر حلوان الزراعي ، المعادي ، القاهرة",
                style: TextStyle(fontSize: 15),
              ),
              leading: Icon(
                Icons.location_on,
                size: 30,
                color: Color.fromRGBO(240, 3, 20, 1.0),
              ),
              onTap: () {},
            ),
            Divider(
              color: Colors.grey.withOpacity(0.5),
            ),
            ListTile(
              title: Text(
                tr('hotline'),
                style: TextStyle(fontSize: 20),
              ),
              subtitle: Text(
                "(+20)1274000460",
                style: TextStyle(fontSize: 15),
              ),
              leading: Icon(
                Icons.call,
                size: 30,
                color: Color.fromRGBO(240, 3, 20, 1.0),
              ),
              onTap: () async {
                await launch("tel://+201274000460");
              },
            ),
            Divider(
              color: Colors.grey.withOpacity(0.5),
            ),
            ListTile(
              title: Text(
                tr('email'),
                style: TextStyle(fontSize: 20),
              ),
              subtitle: Text(
                "info@medmisr.com",
                style: TextStyle(fontSize: 15),
              ),
              leading: Icon(
                Icons.mail,
                size: 30,
                color: Color.fromRGBO(240, 3, 20, 1.0),
              ),
              onTap: () async {
                await launch(
                    "mailto:info@medmisr.com?subject=كيف نستطيع مساعدتك&body=");
              },
            ),
            Divider(
              color: Colors.grey.withOpacity(0.5),
            ),
            ListTile(
              title: Text(
                tr('whatsapp'),
                style: TextStyle(fontSize: 20),
              ),

              leading: Icon(
                 FontAwesomeIcons.whatsapp,
                size: 30,
                color: Color.fromRGBO(240, 3, 20, 1.0),
              ),
              onTap: () async {
                const phoneNumber = "+201274000460";
                String message = "السلام عليكم\n"
                    "انا العميل: ${name}\n"
                    "كنت اريد الاستفسار عن";
                final whatsappUrl =
                    "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}";

                if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                  await launchUrl(Uri.parse(whatsappUrl),
                      mode: LaunchMode.externalApplication);
                } else {
                  // Handle the error
                  print("Could not launch WhatsApp");
                }
              },
            ),
            Divider(
              color: Colors.grey.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

}

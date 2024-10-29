import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatefulWidget {
  ContactUsPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _ContactUsPageState createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  @override
  void initState() {
    super.initState();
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
                "شارع 155 , ميدان الحرية , المعادي, القاهرة",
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
                await launch("mailto:info@medmisr.com?subject=كيف نستطيع مساعدتك&body=");
              },
            ),
          ],
        ),
      ),
    );
  }
}

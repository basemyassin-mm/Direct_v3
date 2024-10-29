import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;
import 'package:easy_localization/easy_localization.dart';

class AboutUsPage extends StatefulWidget {
  final String? title;

  AboutUsPage({Key? key, this.title}) : super(key: key); // Nullable Key and title

  @override
  _AboutUsPageState createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(tr('about_us')), // Use tr() for translations
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: Column(

          children: <Widget>[
            SizedBox(height: 30),
            Row(
              children: <Widget>[
                Container(height: 40, width: 5, color: Colors.red),
                SizedBox(width: 10),
                Expanded(
                  flex: 5,
                  child: Text(
                    tr('about_title_h1'), // Updated translation method
                    style: TextStyle(fontSize: 17, color: Colors.black),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            Text(
              'about_title_h2'.tr(), // Updated translation method
              style: TextStyle(fontSize: 17, color: Colors.grey),
            ),
            SizedBox(height: 20),
            Divider(height: 2, color: Colors.grey.withOpacity(0.9)),
            SizedBox(height: 20),
            Text(
              tr('about_description'), // Updated translation method
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            SizedBox(height: 20),
            Divider(height: 2, color: Colors.grey.withOpacity(0.9)),
            SizedBox(height: 30),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                InkWell(
                  child: Image.asset("assets/facebook.png", height: 50, width: 50),
                  onTap: () {
                    _launchURL("https://www.facebook.com/MedMisr/");
                  },
                ),
                SizedBox(width: 20),
                InkWell(
                  child: Image.asset("assets/twitter.png", height: 50, width: 50),
                  onTap: () {
                    _launchURL("https://twitter.com/medmisr?lang=en");
                  },
                ),
                SizedBox(width: 20),
                InkWell(
                  child: Image.asset("assets/linkedin.png", height: 50, width: 50),
                  onTap: () {
                    _launchURL("https://www.linkedin.com/company/medmisr/");
                    print('Localization initialized: ${EasyLocalization.of(context)?.currentLocale}');
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // Method to launch a URL
  _launchURL(String url) async {
    if (await UrlLauncher.canLaunch(url)) {
      await UrlLauncher.launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}

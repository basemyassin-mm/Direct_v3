import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/ClaimsResultsModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AllServicesPage extends StatefulWidget {
  AllServicesPage({Key? key}) : super(key: key); // Added null safety for key

  @override
  _AllServicesPageState createState() => _AllServicesPageState();
}

class _AllServicesPageState extends State<AllServicesPage> {
  late Future<ClaimsResultsModelAPI> claimResult; // Using late for non-nullable fields

  bool showCardDetails = false;

  @override
  void initState() {
    super.initState();
    claimResult = getClaimsResults(context, "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(tr('medical_results')), // Removed EasyLocalizationProvider and used tr() directly
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        child: FutureBuilder<ClaimsResultsModelAPI>(
          future: claimResult,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text(tr('error')));
            } else if (snapshot.hasData && snapshot.data!.results!.isNotEmpty) {
              return ListView.builder(
                physics: ClampingScrollPhysics(),
                shrinkWrap: true,
                itemCount: snapshot.data!.results!.length,
                itemBuilder: (context, index) {
                  return Card(
                    color: Colors.white,
                    elevation: 2,
                    margin: EdgeInsets.only(top: 10, right: 10, left: 10),
                    child: cardResult(
                      snapshot.data!.results![index].claimId.toString(),
                      snapshot.data!.results![index].type.toString(),
                      snapshot.data!.results![index].createdAt.toString(),
                      snapshot.data!.results![index].url.toString(),
                    ),
                  );
                },
              );
            } else {
              return Center(child: Text(tr('no_data')));
            }
          },
        ),
      ),
    );
  }

  Widget cardResult(String _id, String _name, String _date, String link) {
    return InkWell(
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () => _launchURL(link),
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,

              children: <Widget>[
                Expanded(
                  child: Text(
                    "#روشتة$_id",
                    textAlign: TextAlign.right,

                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
                  flex: 1,
                ),
                Expanded(
                  child: Text(
                    _date,
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Colors.black.withOpacity(0.7), fontSize: 14),
                  ),
                  flex: 2,
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(500),
                    ),
                    child: Center(
                      child: Text(
                        _name,
                        textAlign: TextAlign.left,
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ),
                  flex: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String link) async {
    final Uri url = Uri.parse(link);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}

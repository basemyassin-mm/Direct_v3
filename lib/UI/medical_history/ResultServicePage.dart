import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/ClaimsResultsModelAPI.dart';
import 'package:easy_localization/easy_localization.dart'; // Updated import for Easy Localization
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ResultServicePage extends StatefulWidget {
  final String? calimId; // Use non-nullable type since it's required

  ResultServicePage({Key? key,  this.calimId}) : super(key: key); // Use `required` for non-nullable parameters

  @override
  _ResultServicePageState createState() => _ResultServicePageState();
}

class _ResultServicePageState extends State<ResultServicePage> {
  late Future<ClaimsResultsModelAPI?> claimResult; // Allow null safety for API results

  @override
  void initState() {
    super.initState();
    claimResult = getClaimsResults(context, widget.calimId!); // Assuming this function returns `Future<ClaimsResultsModelAPI?>`
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(tr('medical_results')), // Use `!` for non-null localization
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        child: FutureBuilder<ClaimsResultsModelAPI?>(
          future: claimResult,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator()); // Show loading spinner
            } else if (snapshot.hasError) {
              return Center(child: Text(tr('error'))); // Show error message
            } else if (snapshot.hasData) {
              if (snapshot.data == null || snapshot.data!.results!.isEmpty) {
                return Center(child: Text(tr('no_data'))); // Handle no data
              } else {
                // ListView to display results
                return ListView.builder(
                  physics: ClampingScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: snapshot.data!.results!.length,
                  itemBuilder: (context, index) {
                    var result = snapshot.data!.results![index];
                    return Card(
                      color: Colors.white,
                      elevation: 2,
                      margin: EdgeInsets.only(top: 10, right: 10, left: 10),
                      child: cardResult(
                        result.id.toString(),
                        result.type!,
                        result.createdAt!,
                        result.url!,
                      ),
                    );
                  },
                );
              }
            }
            return Container(); // Fallback in case no data or errors
          },
        ),
      ),
    );
  }

  // Card for displaying result data
  Widget cardResult(String id, String name, String date, String link) {
    return InkWell(
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  flex: 1,
                  child: Text("#$id", textAlign: TextAlign.right, style: TextStyle(color: Colors.red, fontSize: 14)),
                ),
                Expanded(
                  flex: 2,
                  child: Text(date, textAlign: TextAlign.right, style: TextStyle(color: Colors.black.withOpacity(0.7), fontSize: 14)),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(500),
                    ),
                    child: Center(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      onTap: () {
        _launchURL(link);
      },
    );
  }

  // Function to launch URL using url_launcher
  Future<void> _launchURL(String link) async {
    Uri url = Uri.parse(link);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}

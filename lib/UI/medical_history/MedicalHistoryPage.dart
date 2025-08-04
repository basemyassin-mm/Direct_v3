import 'package:directapp/UI/medical_history/ClaimDetailsPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/ClaimModelAPI.dart';
import 'package:easy_localization/easy_localization.dart'; // Updated import for Easy Localization
import 'package:flutter/material.dart';

class MedicalHistoryPage extends StatefulWidget {
  final String? title; // Nullable type for null safety

  MedicalHistoryPage({Key? key, this.title})
      : super(key: key); // Use nullable `Key?` and constructor with null safety

  @override
  _MedicalHistoryPageState createState() => _MedicalHistoryPageState();
}

class _MedicalHistoryPageState extends State<MedicalHistoryPage> {
  late Future<ClaimModelAPI?>
      userClaims; // Allow `ClaimModelAPI?` (nullable type)

  bool showCardDetails = false;

  @override
  void initState() {
    super.initState();
    userClaims = fetchClaims(
        context); // Assuming fetchClaims returns a Future<ClaimModelAPI?>
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop, // Set up the back navigation
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(tr('medical_history')), // Ensure non-null usage with `!`
          backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
        ),
        body: Container(
          child: FutureBuilder<ClaimModelAPI?>(
            future: userClaims,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                    child:
                        CircularProgressIndicator()); // Show loading spinner while waiting
              } else if (snapshot.hasError) {
                return Center(
                    child: Text(tr('no_internet'))); // Show error message
              } else if (snapshot.hasData) {
                if (snapshot.data == null || snapshot.data!.user!.isEmpty) {
                  return Center(
                      child: Text(tr('no_data'))); // Handle null or empty list
                } else {
                  // ListView for displaying data
                  return ListView.builder(
                    physics: ClampingScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: snapshot.data!.user!.length,
                    itemBuilder: (context, index) {
                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        margin: EdgeInsets.only(top: 10, right: 10, left: 10),
                        child: cardHistory(
                          snapshot.data!.user![index].id.toString(),
                          snapshot.data!.user![index].status!,
                          snapshot.data!.user![index].created_at!,
                        ),
                      );
                    },
                  );
                }
              }
              return Container(); // Fallback in case no data and no error
            },
          ),
        ),
      ),
    );
  }

  // Card for History Item
  Widget cardHistory(String id, String type, String date) {
    return InkWell(
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      //  onTap: () {
      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => ClaimDetailsPage(id: id),
      //     ),
      //   );
      // },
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
                  child: Text("# $id",
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Colors.red, fontSize: 14)),
                ),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        type,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    date,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Colors.black.withOpacity(0.7), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Card for displaying table of details (medicine)
  Widget cardTable(String quantity, String medicineName, String netPrice) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.all(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                  child: Text(quantity,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black, fontSize: 15)),
                  flex: 1),
              Expanded(
                  child: Text(medicineName,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black, fontSize: 15)),
                  flex: 1),
              Expanded(
                  child: Text(netPrice,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black, fontSize: 15)),
                  flex: 1),
            ],
          ),
        ),
        Divider(color: Colors.grey.withOpacity(0.8)),
      ],
    );
  }

  // Handle back navigation with confirmation
  Future<bool> _onWillPop() async {
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/HomePage', (Route<dynamic> route) => false);
    return true;
  }
}

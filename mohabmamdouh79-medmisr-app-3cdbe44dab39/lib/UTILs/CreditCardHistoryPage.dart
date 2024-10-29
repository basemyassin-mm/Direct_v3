import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'APIs.dart';
import 'ClaimModelAPI.dart';
import 'ClaimsResultsModelAPI.dart';

class CreditCardHistoryPage extends StatefulWidget {
  CreditCardHistoryPage({Key? key, this.calimId}) : super(key: key);

  final String? calimId;

  @override
  _CreditCardHistoryPageState createState() => _CreditCardHistoryPageState();
}

class _CreditCardHistoryPageState extends State<CreditCardHistoryPage> {
  late Future<ClaimsResultsModelAPI> claimResult;

  bool showCardDetails = false;

  @override
  void initState() {
    super.initState();
    claimResult = getClaimsResults(context, widget.calimId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("وسائل الدفع"),
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, "/PayWithVisaPage");
        },
        icon: Icon(
          Icons.add,
          color: Colors.red,
        ),
        label: Text(
          "أضافة",
          style: TextStyle(color: Colors.red),
        ),
        splashColor: Colors.white,
        backgroundColor: Colors.white,
        isExtended: true,
      ),
      body: Container(
        child: FutureBuilder<ClaimsResultsModelAPI>(
          future: claimResult,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data?.results?.length == 0) {
                return Center(
                  child: Text("لا يوجد بيانات لعرضها"),
                );
              } else {
                return ListView.builder(
                  physics: ClampingScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: snapshot.data?.results?.length,
                  itemBuilder: (context, index) {
                    return Card(
                      color: Colors.white,
                      elevation: 1,
                      margin: EdgeInsets.only(top: 5, right: 10, left: 10),
                      child: cardHistoryResult(
                          "01512105105015015015" +
                              snapshot.data!.results![index].id.toString(),
                          "حذف"),
                    );
                  },
                );
              }
            } else if (snapshot.hasError) {
              return Center(child: Text("لقد حدث خطأ حاول مجددا"));
            }
            // By default, show a loading spinner.
            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget cardHistoryResult(String _id, String _name) {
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
              textDirection: TextDirection.rtl,
              children: <Widget>[
                Expanded(
                  child: Text(
                    _id,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                  flex: 5,
                ),
                Expanded(
                  child: InkWell(
                    key: Key(_id.toString()),
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(500)),
                      child: Center(
                        child: Text(
                          _name,
                          textAlign: TextAlign.left,
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                    onTap: () {
                      print(_id);
                    },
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
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
    }
  }
}
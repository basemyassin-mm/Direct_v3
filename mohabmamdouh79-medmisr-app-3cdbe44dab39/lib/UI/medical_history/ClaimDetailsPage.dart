import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/UI/medical_history/ResultServicePage.dart';
import 'package:directapp/UI/UploadServicePage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/ClaimDetailsModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class ClaimDetailsPage extends StatefulWidget {
  ClaimDetailsPage({Key? key, this.id}) : super(key: key);
  final String? id;

  @override
  _ClaimDetailsPageState createState() => _ClaimDetailsPageState();
}

class _ClaimDetailsPageState extends State<ClaimDetailsPage> {
  List<ClaimDetailsModelAPI>? dataList;
  List<ClaimDiagnosis> diagnosis = [];
  List<ClaimDrugs> medicineList = [];
  List<ClaimServices> servicesList = [];
  List<ClaimDentalService> dentalServiceList = [];
  List<ClaimTransactions> receiptList = [];
  bool loading = true;
  bool foundData = true;
  bool noInternet = false;

  @override
  void initState() {
    // TODO: implement initState

    checkInternet();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            centerTitle: true,
            title: Text("${tr('details')}"),
            backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
          ),
          body: noInternet == true
              ? Center(
                  child: Text("${tr('no_internet')}"),
                )
              : foundData == false
                  ? Center(
                      child: Text("${tr('no_data')}"),
                    )
                  : loading == true
                      ? Center(
                          child: CircularProgressIndicator(),
                        )
                      : SingleChildScrollView(
                          child: Column(
                          children: <Widget>[
                            SizedBox(
                              height: 30,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  child: InkWell(
                                    splashColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          "${tr('send_medical_results')}",
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Icon(
                                          Icons.attach_file,
                                          color: Colors.black,
                                          size: 15,
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        new MaterialPageRoute(
                                            builder: (context) =>
                                                new UploadServicePage(
                                                  calimId: widget.id,
                                                )),
                                      );
                                    },
                                  ),
                                  flex: 1,
                                ),
                                Expanded(
                                  child: InkWell(
                                    splashColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                        "${tr('medical_results')}",
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Icon(
                                          Icons.assessment,
                                          color: Colors.black,
                                          size: 15,
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        new MaterialPageRoute(
                                            builder: (context) =>
                                                new ResultServicePage(
                                                  calimId: widget.id,
                                                )),
                                      );
                                    },
                                  ),
                                  flex: 1,
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                              ],
                            ),
                            diagnosis.length == 0
                                ? Container()
                                : Card(
                                    margin: EdgeInsets.only(
                                        left: 15, right: 15, top: 20),
                                    elevation: 2,
                                    child: Column(
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Center(
                                            child: Text(
                                         "${tr('diagnosis')}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                        Container(
                                          padding: EdgeInsets.all(15),
                                          child: Text(
                                            diagnosis[0].diagnosis!.name!.ar!,
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            medicineList.length == 0
                                ? Container()
                                : Card(
                                    margin: EdgeInsets.only(
                                        left: 15, right: 15, top: 20),
                                    elevation: 2,
                                    child: Column(
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Center(
                                            child: Text(
                                          "${tr('drugs')}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                        Container(
                                          padding: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 10,
                                              bottom: 0),
                                          child: ListView.builder(
                                            physics: ClampingScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: medicineList.length,
                                            itemBuilder: (context, index) {
                                              return Container(
                                                  child: cardMedicineTable(
                                                      medicineList[index]
                                                          .drug!
                                                          .name!
                                                          .ar!,
                                                      medicineList[index]
                                                              .calculatedQuantityBox
                                                              .toString() +
                                                          " علبة " +
                                                          " - " +
                                                          medicineList[index]
                                                              .calculatedQuantityPack
                                                              .toString() +
                                                          " شريط "));
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            servicesList.length == 0
                                ? Container()
                                : Card(
                                    margin: EdgeInsets.only(
                                        left: 15,
                                        right: 15,
                                        top: 20,
                                        bottom: 10),
                                    elevation: 2,
                                    child: Column(
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Center(
                                            child: Text(
                                          "${tr('services')}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                        Container(
                                          padding: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 10,
                                              bottom: 0),
                                          child: ListView.builder(
                                            physics: ClampingScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: servicesList.length,
                                            itemBuilder: (context, index) {
                                              return Container(
                                                  child: cardOneColumnTable(
                                                      servicesList[index]
                                                          .service!
                                                          .name!
                                                          .ar!));
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            dentalServiceList.length == 0
                                ? Container()
                                : Card(
                                    margin: EdgeInsets.only(
                                        left: 15,
                                        right: 15,
                                        top: 20,
                                        bottom: 10),
                                    elevation: 2,
                                    child: Column(
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Center(
                                            child: Text(
                                          "${tr('dental')}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                        Container(
                                          padding: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 10,
                                              bottom: 0),
                                          child: ListView.builder(
                                            physics: ClampingScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: dentalServiceList.length,
                                            itemBuilder: (context, index) {
                                              return Container(
                                                  child: cardOneColumnTable(
                                                      dentalServiceList[index]
                                                          .service!
                                                          .name!
                                                          .ar!));
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            receiptList.length == 0
                                ? Container()
                                : Card(
                                    margin: EdgeInsets.only(
                                        left: 15,
                                        right: 15,
                                        top: 20,
                                        bottom: 10),
                                    elevation: 2,
                                    child: Column(
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Center(
                                            child: Text(
                                          "الفواتير",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                        Container(
                                          padding: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 10,
                                              bottom: 0),
                                          child: ListView.builder(
                                            physics: ClampingScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: receiptList.length,
                                            itemBuilder: (context, index) {
                                              return Container(
                                                  child: cardReceiptTable(
                                                      receiptList[index]
                                                          .id
                                                          .toString(),
                                                      receiptList[index]
                                                          .netAmount
                                                          .toString(),
                                                      receiptList[index]
                                                          .receiptLink!));
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            SizedBox(
                              height: 30,
                            ),
                          ],
                        )),
        )
        // This trailing comma makes auto-formatting nicer for build methods.
        );
  }

  Widget cardOneColumnTable(String _name) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.all(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  _name,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontSize: 15),
                ),
                flex: 1,
              ),
            ],
          ),
        ),
        Divider(
          color: Colors.grey.withOpacity(0.8),
        ),
      ],
    );
  }

  Widget cardMedicineTable(String _name, String _quantity) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.all(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  _name,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontSize: 15),
                ),
                flex: 1,
              ),
              SizedBox(
                width: 30,
              ),
              Expanded(
                child: Text(_quantity,
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Colors.black, fontSize: 15)),
                flex: 1,
              ),
            ],
          ),
        ),
        Divider(
          color: Colors.grey.withOpacity(0.8),
        ),
      ],
    );
  }

  Widget cardReceiptTable(
      String _name, String _totalPrice, String _receiptLink) {
    return Column(
      children: <Widget>[
        InkWell(
          child: Container(
            margin: EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text(
                    "$_name#",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 15),
                  ),
                  flex: 1,
                ),
                Expanded(
                  child: Text(_totalPrice + " EGP ",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black, fontSize: 15)),
                  flex: 1,
                ),
              ],
            ),
          ),
          onTap: () {
            _launchURL(_receiptLink);
          },
        ),
        Divider(
          color: Colors.grey.withOpacity(0.8),
        ),
      ],
    );
  }

  void checkInternet() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      print("Connectivity Result: $connectivityResult");
      bool hasInternet = await checkInternetConnection();
    if (hasInternet) {
      setState(() {
        noInternet = false;
      });
      getData();
    } else {
      // If not connected to mobile or Wi-Fi, set noConnection to true
      print("Neither mobile data nor Wi-Fi is connected.");
      setState(() {
        noInternet = true;
      });
    }
    } catch (e) {
      // Handle any exceptions, such as SocketException or TimeoutException
      print("Error while checking internet connection: $e");
      setState(() {
        noInternet = true;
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
  void getData() {
    fetchClaimDetails(context, widget.id!).then((response) {
      if (response!.claim!.claimDiagnosis!.length! == 0 &&
          response.claim!.claimDrugs!.length == 0 &&
          response.claim!.claimServices!.length == 0 &&
          response.claim!.claimDentalService!.length == 0 &&
          response.claim!.claimTransactions!.length == 0) {
        setState(() {
          foundData = false;
        });
      } else {
        setState(() {
          diagnosis.addAll(response.claim!.claimDiagnosis!);
          medicineList.addAll(response.claim!.claimDrugs!);
          servicesList.addAll(response.claim!.claimServices!);
          dentalServiceList.addAll(response.claim!.claimDentalService!);
          receiptList.addAll(response.claim!.claimTransactions!);
          loading = false;
        });
      }
    });
  }

  _launchURL(String receiptLink) async {
    String url = receiptLink;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }
}

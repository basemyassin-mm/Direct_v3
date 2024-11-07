import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

import '../../UTILs/getAllLabServicesListModelAPI.dart';

class CheckoutPage extends StatefulWidget {
  CheckoutPage(
      {Key? key,
      this.title,
      this.grossPrice,
      this.netPrice,
      this.createClaimsList,
      this.type,
        this.failedMessage,
      this.message})
      : super(key: key);

  final String? title;
  final String? grossPrice;
  final String? netPrice;
  final List<dynamic>? createClaimsList;
  String? type;
  String? message;
  String? failedMessage;

  @override
  _CheckoutPageState createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {

  @override
  void initState() {
    // TODO: implement initState
    print(widget.failedMessage);
    if (widget.type == "drugs") {
      List<DrugsData> drugsList =
          (widget.createClaimsList as List<DrugsData>?) ?? [];
      createClaimFromDrugsList(context, drugsList);

      print(widget.createClaimsList!.length);
    } else {
      List<DataServices> servicesList =
          (widget.createClaimsList as List<DataServices>?) ?? [];
      createClaimFromServicesList(context, servicesList);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text("${tr('checkout')}"),
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(25), topLeft: Radius.circular(25)),
        ),
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              Center(
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  child: Card(
                    color: Colors.white,
                    child: Container(
                      padding: EdgeInsets.only(
                          left: 20, right: 20, top: 20, bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_outline,
                            size: 100,
                            color: Colors.redAccent,
                          ),

                          Text(
                            widget.failedMessage == null ? tr('successfully_done') : tr('unsuccessfully_done'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          widget.message!.isEmpty != 0
                              ? Container()
                              : Text(
                                  "${tr('you_saved')} ${(double.parse(widget.grossPrice!) - double.parse(widget.netPrice!)).abs().toStringAsFixed(2)} ${tr('pound')} ",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.withOpacity(0.8)),
                                ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            widget.message!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 18,
                                color: Colors.red,
                                fontWeight: FontWeight.bold),
                          ),
                          widget.message!.isEmpty != 0
                              ? Container()
                              : Text(
                                  "${tr('after_payment_text1')} ${widget.netPrice} ${tr('pound')}  ${tr('after_payment_text2')} ",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 15, color: Colors.blueGrey),
                                ),
                          SizedBox(
                            height: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              InkWell(
                child: Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    child: Card(
                      color: Colors.white,
                      child: Container(
                        padding: EdgeInsets.only(
                            left: 20, right: 20, top: 10, bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              tr('go_home'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Color.fromRGBO(240, 3, 20, 1.0)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                onTap: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setStringList("type", []);
                  await prefs.setStringList("category_id", []);
                  await prefs.setStringList("provider_id", []);
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      '/HomePage', (Route<dynamic> route) => false);
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}

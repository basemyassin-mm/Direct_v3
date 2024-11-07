import 'dart:convert';
import 'package:directapp/UI/PaymentWebviewPage.dart';
import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:url_launcher/url_launcher.dart' as UrlLauncher;
import 'package:url_launcher/url_launcher.dart';

class ServicesCheckoutPage extends StatefulWidget {
  ServicesCheckoutPage(
      {Key? key,
      this.payAmount,
      this.grossPrice,
      this.createClaimsServicesList,
      this.type})
      : super(key: key);

  final String? payAmount;
  final String? grossPrice;
  final List<DataServices>? createClaimsServicesList;
  final String? type;

  @override
  _ServicesCheckoutPageState createState() => _ServicesCheckoutPageState();
}

class _ServicesCheckoutPageState extends State<ServicesCheckoutPage> {
  int counter = 0;
  bool checked = false;
  String _code = "";
  String paymentMethod = "";
  double balance = 0.0;

  @override
  void initState() {
    // TODO: implement initState
    getBalance();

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
      floatingActionButton: floatingActionWidget(
          context,
          widget.payAmount,
          paymentMethod,
          widget.grossPrice,
          widget.createClaimsServicesList!,
          widget.type!),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Container(
        decoration: BoxDecoration(
          color: Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(25), topLeft: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height,
            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 80),
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  noteWidget(context),
                  SizedBox(
                    height: 5,
                  ),
                  orderedItemsWidget(context, widget.createClaimsServicesList),
                  SizedBox(
                    height: 5,
                  ),
                  Center(
                    child: Container(
                      width: MediaQuery.of(context).size.width,
                      child: Card(
                        color: Colors.white,
                        child: Container(
                          padding: EdgeInsets.only(top: 5, bottom: 5),
                          child: Theme(
                            data: ThemeData(
                                dividerColor: Colors.white,
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                hintColor: Colors.black,
                                iconTheme:
                                    IconThemeData(size: 30, opacity: 1.0),
                                fontFamily: 'Cairo'),
                            child: ExpansionTile(
                              title: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    "${tr('payment_method')}",
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        fontSize: 16),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: <Widget>[
                                      Icon(
                                        Icons.attach_money,
                                        color: Color.fromRGBO(240, 3, 20, 1.0),
                                        size: 14,
                                      ),
                                      Text(
                                        "$paymentMethod",
                                        textAlign: TextAlign.start,
                                        style: TextStyle(fontSize: 15),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              children: [paymentMethodSelection(context)]
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Center(
                      child: Container(
                          width: MediaQuery.of(context).size.width,
                          child: Card(
                              color: Colors.white,
                              child: Container(
                                margin: EdgeInsets.only(
                                    left: 10, right: 10, top: 15, bottom: 15),
                                child: promoCode(
                                    context, addPromoEditeText, redeemButton),
                              )))),
                  SizedBox(
                    height: 70,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget boxCounterWidget() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
          borderRadius: BorderRadius.all(Radius.circular(5.0))),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: 0,
            child: roundButton(
                Icons.add,
                BorderRadius.only(
                    topRight: Radius.circular(5.0),
                    bottomRight: Radius.circular(5.0)), () {
              if (counter >= 10) {
              } else {
                setState(() {
                  counter++;
                });
              }
            }),
          ),
          Center(
              child: Text(
            "$counter",
            style: TextStyle(
                color: Color.fromRGBO(240, 3, 20, 1.0),
                fontWeight: FontWeight.bold,
                fontSize: 15),
          )),
          Positioned(
            left: 0,
            child: roundButton(
                Icons.remove,
                BorderRadius.only(
                    topLeft: Radius.circular(5.0),
                    bottomLeft: Radius.circular(5.0)), () {
              if (counter <= 1) {
              } else {
                setState(() {
                  counter--;
                });
              }
            }),
          )
        ],
      ),
    );
  }

  //@Todo Create Textfield of card widget
  Widget addPromoEditeText() {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 10,
          ),
          Expanded(
            child: TextField(
              onChanged: (val) {
                _code = val;
              },
              style: TextStyle(fontSize: 12),
              maxLines: 1,
              cursorColor: Colors.red,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  labelStyle: TextStyle(fontWeight: FontWeight.bold),
                  hintText: tr('add_promocode'),
                  counterText: ""),
            ),
          ),
        ],
      ),
    );
  }

  //@Todo create go Button and check the internet and validations when clicked
  Widget redeemButton() {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Center(
        child: Container(
          padding: EdgeInsets.only(top: 7, bottom: 7, right: 10, left: 10),
          margin: EdgeInsets.only(left: 5, right: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadiusDirectional.all(Radius.circular(10)),
            color: Color.fromRGBO(240, 3, 20, 1.0),
          ),
          child: Center(
            child: Text(
              tr('redeem'),
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12),
            ),
          ),
        ),
      ),
      onTap: () async {
        if (_code.isEmpty) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('${tr('code_empty')}')));
        } else {
          showDialog(
            context: context,
            builder: (context) => Center(
              child: CircularProgressIndicator(),
            ),
          );
          SharedPreferences prefs = await SharedPreferences.getInstance();
          patientAddPromoCode(context, prefs.getString('api_token')!, _code)
              .then((response) {
            if (response.statusCode.toString().contains("200") == true) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(json.decode(response.body)['message'])));
              setState(() {
                balance = balance +
                    double.parse(
                        json.decode(response.body)['promoCode']['amount']);
              });
            } else {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(json.decode(response.body)['message'])));
            }
          });
        }
      },
      borderRadius: BorderRadius.circular(10),
    );
  }

  Future<void> getBalance() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      // Cast the retrieved value to String? safely
      String? balanceStr = prefs.getString('balance');

      if (balanceStr != null && balanceStr.isNotEmpty) {
        double? fetchedBalance = double.tryParse(balanceStr);
        if (fetchedBalance != null) {
          setState(() {
            balance = fetchedBalance;
            paymentMethod = double.parse(widget.payAmount!) <= balance
                ? tr('wallet')
                : tr('fawry');
          });
        } else {
          throw Exception("Invalid balance format");
        }
      } else {
        throw Exception("Balance not found in SharedPreferences");
      }
    } catch (e) {
      // Handle the error and notify the user
      setState(() {
        balance = 0.0; // Set a default value if there's an error
        paymentMethod = tr('fawry'); // Default payment method on error
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error retrieving balance: ${e.toString()}")),
      );
    }
  }
  Widget paymentMethodSelection(BuildContext context) {
    return Column(
      children: <Widget>[
        RadioListTile<String>(
          title: Text("${tr('fawry')}"),
          value: "${tr('fawry')}",
          groupValue: paymentMethod,
          onChanged: (String? value) {
            if (value != null) {
              setState(() {
                paymentMethod = value;
              });
            }
          },
        ),
        RadioListTile<String>(
          title: Text("${tr('visa_mastercard')}"),
          value: "${tr('visa_mastercard')}",
          groupValue: paymentMethod,
          onChanged: (String? value) {
            if (value != null) {
              setState(() {
                paymentMethod = value;
              });
            }
          },
        ),
        RadioListTile<String>(
          title: Row(
            children: [
              Text("${tr('wallet')}"),
              if (double.parse(widget.payAmount!) <= balance)
                Text(' ($balance)', style: TextStyle(color: Colors.grey)),
            ],
          ),
          value: "${tr('wallet')}",
          groupValue: paymentMethod,
          onChanged: (String? value) {
            if (value == "${tr('wallet')}" &&
                double.parse(widget.payAmount!) > balance) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${tr('balance_less_than_payment')}")),
              );
            } else {
              if (value != null) {
                setState(() {
                  paymentMethod = value;
                });
              }
            }
          },
        ),
      ],
    );
  }
}

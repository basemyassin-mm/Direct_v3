import 'dart:convert';
import 'package:directapp/UI/PaymentWebviewPage.dart';
import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

class DrugsCheckoutPage extends StatefulWidget {
  final String? payAmount;
  final String ?grossPrice;
  final List<DrugsData>? createClaimsDrugsList;
  final String? type;

  const DrugsCheckoutPage({
    Key? key,
     this.payAmount,
     this.grossPrice,
     this.createClaimsDrugsList,
     this.type,
  }) : super(key: key);

  @override
  _DrugsCheckoutPageState createState() => _DrugsCheckoutPageState();
}

class _DrugsCheckoutPageState extends State<DrugsCheckoutPage> {
  int counter = 0;
  String _code = "";
  String paymentMethod = "";
  double balance = 0.0;

  @override
  void initState() {
    super.initState();
    getBalance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text("${tr('checkout')}"),
        backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      ),
      floatingActionButton: floatingActionWidget(
          context,
          widget.payAmount!,
          paymentMethod,
          widget.grossPrice!,
          widget.createClaimsDrugsList!,
          "drugs"),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Container(
        decoration: BoxDecoration(
          color: const Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(25), topLeft: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              noteWidget(context),
              const SizedBox(height: 5),
              orderedItemsWidget(context, widget.createClaimsDrugsList),
              const SizedBox(height: 5),
              paymentMethodCard(context),
              const SizedBox(height: 5),
              promoCodeCard(context),
              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the Payment Method selection card
  Widget paymentMethodCard(BuildContext context) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Card(
          color: Colors.white,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Theme(
              data: ThemeData(
                dividerColor: Colors.white,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hintColor: Colors.black,
                iconTheme: const IconThemeData(size: 30, opacity: 1.0),
                fontFamily: 'Cairo',
              ),
              child: ExpansionTile(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "${tr('payment_method')}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 16),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        const Icon(
                          Icons.attach_money,
                          color: Color.fromRGBO(240, 3, 20, 1.0),
                          size: 14,
                        ),
                        Text(
                          paymentMethod,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ],
                ),
                children: <Widget>[
                  paymentMethodSelection(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Replaces the deprecated RadioButtonGroup with RadioListTile widgets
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

  /// Builds the Promo Code selection card
  Widget promoCodeCard(BuildContext context) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Card(
          color: Colors.white,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            child: promoCode(context, addPromoEditeText, redeemButton),
          ),
        ),
      ),
    );
  }

  /// Builds the Promo Code input field
  Widget addPromoEditeText() {
    return Row(
      children: <Widget>[
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            onChanged: (val) {
              _code = val;
            },
            style: const TextStyle(fontSize: 12),
            cursorColor: Colors.red,
            decoration: InputDecoration(
                border: InputBorder.none,
                hintText:"${ tr('add_promocode')}",
                counterText: ""),
          ),
        ),
      ],
    );
  }

  /// Builds the Redeem button with validations and network call
  Widget redeemButton() {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color.fromRGBO(240, 3, 20, 1.0),
          ),
          child: Center(
            child: Text(
             "${ tr('redeem')}",
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12),
            ),
          ),
        ),
      ),
      onTap: () async {
        if (_code.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${tr('code_empty')}")),
          );
        } else {
          // Show loading indicator
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return Center(child: CircularProgressIndicator());
            },
          );

          SharedPreferences prefs = await SharedPreferences.getInstance();
          var response = await patientAddPromoCode(
              context, prefs.getString('api_token') ?? '', _code);

          // Hide loading indicator
          Navigator.of(context).pop();

          if (response.statusCode.toString().contains("200")) {
            final promoData = json.decode(response.body);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(promoData['message'])),
            );
            setState(() {
              balance += double.parse(promoData['promoCode']['amount']);
            });
          } else {
            final errorMessage = json.decode(response.body)['message'];
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(errorMessage)),
            );
          }
        }
      },
    );
  }

  /// Retrieves the user's balance from SharedPreferences
  Future<void> getBalance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      balance = double.parse(prefs.getString('balance') ?? '0');
      paymentMethod = double.parse(widget.payAmount!) <= balance
          ? "${tr('wallet')}"
          : "${tr('fawry')}";
    });
  }

  /// Placeholder for your floating action widget
  Widget floatingActionWidget(
      BuildContext context,
      String payAmount,
      String paymentMethod,
      String grossPrice,
      List<DrugsData> createClaimsDrugsList,
      String type) {
    // Implement your floatingActionWidget logic here
    // Example:
    return FloatingActionButton(
      onPressed: () {
        // Your action here
      },
      child: Icon(Icons.payment),
    );
  }
}

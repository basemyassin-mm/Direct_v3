import 'dart:convert';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

class ItemsCheckoutPage extends StatefulWidget {
  final List<Items>? items;
  final String? payAmount;
  final String? grossPrice;

  const ItemsCheckoutPage({
    Key? key,
     this.items,
    this.payAmount,
    this.grossPrice,
  }) : super(key: key);

  @override
  _ItemsCheckoutPageState createState() => _ItemsCheckoutPageState();
}

class _ItemsCheckoutPageState extends State<ItemsCheckoutPage> {
  int counter = 0;
  bool checked = false;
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
        title: Text(tr('checkout')),
        backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      ),
      floatingActionButton: floatingActionWidgetItemsCheckout(
          context, widget.payAmount ?? '', paymentMethod, widget.grossPrice ?? '', 'itemCheckout'),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Container(
        decoration: const BoxDecoration(
          color: Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(25), topLeft: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height,
            padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 80),
            child: Column(
              children: <Widget>[
                noteWidget(context),
                const SizedBox(height: 5),
                orderedItemsWidget(context, widget.items),
                const SizedBox(height: 5),
                buildPaymentMethod(),
                const SizedBox(height: 5),
                buildPromoCodeWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPaymentMethod() {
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
                      tr('payment_method'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.attach_money, color: Color.fromRGBO(240, 3, 20, 1.0), size: 14),
                        Text(
                          paymentMethod,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ],
                ),
                children: <Widget>[
                  buildPaymentOptions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPaymentOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: Column(
        children: [
          RadioListTile<String>(
            value: tr('fawry'),
            groupValue: paymentMethod,
            title: Text(tr('fawry')),
            onChanged: (String? value) {
              setState(() {
                paymentMethod = value!;
              });
            },
          ),
          RadioListTile<String>(
            value: tr('visa_mastercard'),
            groupValue: paymentMethod,
            title: Text(tr('visa_mastercard')),
            onChanged: (String? value) {
              setState(() {
                paymentMethod = value!;
              });
            },
          ),
          RadioListTile<String>(
            value: tr('wallet'),
            groupValue: paymentMethod,
            title: Row(
              children: [
                Text(tr('wallet')),
                if (double.parse(widget.payAmount ?? '0') <= balance) Text(' ($balance)')
              ],
            ),
            onChanged: (String? value) {
              if (double.parse(widget.payAmount ?? '0') > balance) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('balance_less_than_payment'))),
                );
              } else {
                setState(() {
                  paymentMethod = value!;
                });
              }
            },
          ),
        ],
      ),

    );
  }

  Widget buildPromoCodeWidget() {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Card(
          color: Colors.white,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            child: promoCode(context, addPromoEditeText, redeemButton),
          ),
        ),
      ),
    );
  }

  Widget addPromoEditeText() {
    return Container(
      child: Row(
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
                hintText: tr('add_promocode'),
                counterText: "",
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget redeemButton() {
    return InkWell(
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
              tr('redeem'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ),
      ),
      onTap: () async {
        if (_code.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('code_empty'))),
          );
        } else {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return Center(
                child: CircularProgressIndicator(),
              );
            },
          );

          SharedPreferences prefs = await SharedPreferences.getInstance();
          var response = await patientAddPromoCode(context, prefs.getString('api_token') ?? '', _code);

          Navigator.of(context).pop(); // Close progress indicator

          if (response.statusCode == 200) {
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

  getBalance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      balance = double.parse(prefs.getString('balance') ?? '0');
      paymentMethod = double.parse(widget.payAmount ?? '0') <= balance
          ? tr('wallet')
          : tr('fawry');
    });
  }
}

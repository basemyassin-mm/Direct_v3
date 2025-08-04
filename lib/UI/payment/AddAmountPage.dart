import 'dart:async';
import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:directapp/UI/payment/VodafonCashPage.dart';

import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_paymob/flutter_paymob.dart';


class AddAmountPage extends StatefulWidget {
  AddAmountPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _AddAmountPageState createState() => _AddAmountPageState();
}

class _AddAmountPageState extends State<AddAmountPage> {
  String _amount = "";
  String paymentMethod = "";

  @override
  void initState() {
    // TODO: implement initState
    Timer(Duration(milliseconds: 50), () {
      setState(() {
        paymentMethod = "${tr('fawry')}";
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Container(
          margin:
              EdgeInsets.only(top: 0.0, left: 10.0, right: 5.0, bottom: 0.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                new BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  offset: new Offset(0.0, 0.0),
                  blurRadius: 3.0,
                )
              ],
            ),
            child: IconButton(
              icon: new Icon(
                Icons.arrow_back,
                color: Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: Container(
        margin: EdgeInsets.only(left: 15, right: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            SizedBox(
              height: 10,
            ),
            Center(
                child: Text(
              tr('add_amount'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            )),
            SizedBox(
              height: 20,
            ),
            amountCard(),
            SizedBox(
              height: 20,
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
                          iconTheme: IconThemeData(size: 30, opacity: 1.0),
                          fontFamily: 'Cairo'),
                      child: ExpansionTile(
                        initiallyExpanded: true,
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
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                        children: <Widget>[
                          Container(
                            padding:
                                EdgeInsets.only(top: 10, left: 15, right: 15),
                            child: buildPaymentRadioButtons(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            goButton(),
          ],
        ),
      ),
    );
  }

  // Custom Radio Button Group for payment methods
  Widget buildPaymentRadioButtons() {
    return Column(
      children: <Widget>[
        ListTile(
          title: Text(tr('fawry')),
          leading: Radio<String>(
            value: 'fawry',
            groupValue: paymentMethod,
            onChanged: (String? value) {
              setState(() {
                paymentMethod = value!;
              });
            },
          ),
        ),
        ListTile(
          title: Text(tr('visa_mastercard')),
          leading: Radio<String>(
            value: 'visa_mastercard',
            groupValue: paymentMethod,
            onChanged: (String? value) {
              setState(() {
                paymentMethod = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget amountCard() {
    return Container(
      child: new Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Card(
            elevation: 0,
            color: Colors.white,
            shape: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(10)),
            child: Container(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(3),
                      child: TextField(
                        onChanged: (val) {
                          _amount = val;
                        },
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        cursorColor: Colors.black,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            counterText: '',
                            contentPadding: EdgeInsets.only(
                                right: 10, top: 10, bottom: 10, left: 10)),
                      ),
                    ),
                    flex: 4,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget goButton() {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Center(
        child: Container(
          height: 50,
          width: MediaQuery.of(context).size.width / 1.5,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withOpacity(0.1),
                blurRadius: 10.0,
                spreadRadius: 5.0,
              ),
            ],
          ),
          child: Center(
            child: Text(
              tr('continues'),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
      onTap: () async {
        if (_amount.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('check_amount'))), // Localized message
          );
        } else {
          try {
            switch (paymentMethod) {
              case 'fawry':
                print("THIS IS AMMOUNT PAGE PAYMENT METHOD :${paymentMethod}");
                String? refCode = await checkoutFawry(context, _amount);
                showFawryDialog(context, refCode!);
                break;

              case 'visa_mastercard':
                FlutterPaymob.instance.payWithCard (
                  context: context,
                  currency: "EGP",
                  amount: int.parse(_amount).toDouble(),
                  // paymentKey: await getPaymentKey(context, _amount.toString()),
                  onPayment: (response) {
                    print("Card Payment Success: ${response.success}");
                    print("Message: ${response.message}");
                    print("transactionID: ${response.transactionID}");
                    print("responseCode: ${response.responseCode}");
                    if (response.responseCode == 0) {
                      print(response.message);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(response.message ?? "Payment Successful")),
                      );
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutPage(
                              message: "${'pay_with_visa_response'.tr()}",
                              failedMessage: null,
                            ),
                          ),
                        );
                      });
                    }
                    else{
                      print(response.message);
                      Navigator.pop(context);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutPage(
                              message: "${'pay_with_visa_response_failed'.tr()}",
                              failedMessage: "unsuccessfully_done",
                            ),
                          ),
                        );
                      });
                    }
                  },
                );
                break;

              case 'vodafon_cash':
                print("THIS IS AMMOUNT PAGE PAYMENT METHOD :${paymentMethod}");
                String vodafonCashUrl =
                    await generateAcceptWalletlink(context, _amount.toString());

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VodafonCashPage(url: vodafonCashUrl),
                  ),
                );
                break;

              case 'bank_installment':
                print("THIS IS AMMOUNT PAGE PAYMENT METHOD :${paymentMethod}");
                String paymentKey =
                    await getPaymentKey(context, _amount.toString());
                print("bank Payment");
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VodafonCashPage(
                      url:
                          "https://accept.paymob.com/api/acceptance/iframe/245713?token=$paymentKey/",
                    ),
                  ),
                );
                break;

              default:
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text(tr('invalid_payment_method'))), // Error message
                );
                break;
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(tr('payment_error'))), // General error handling
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(5),
    );
  }

  // static const platform = const MethodChannel('medmisr.flutter.accept/pay');
  //
  // Future<void> _pay(paymentKey) async {
  //   try {
  //     await platform.invokeMethod('pay', {
  //       "lang": Localizations.localeOf(context).languageCode,
  //       "paymentKey": "$paymentKey"
  //     });
  //   } on PlatformException catch (e) {
  //     print('PlatformException: ${e.message}, Details: ${e.details}');
  //   } catch (e) {
  //     print('Unexpected error: $e');
  //   }
  // }
}

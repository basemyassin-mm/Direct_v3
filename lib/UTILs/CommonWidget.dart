import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CircleWidget.dart';
import 'package:directapp/UTILs/Fawry.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_paymob/flutter_paymob.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

Widget payButtonInPay(BuildContext context, totalPrice, text) {
  return Stack(
    children: <Widget>[
      Center(
          child: Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold))),
      Positioned(
        right: 20,
        top: 15,
        child: RichText(
          text: TextSpan(
              text: "$totalPrice",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
              children: [
                TextSpan(
                  text: " ${'egp'.tr()}",
                  style: TextStyle(
                      color: Color.fromRGBO(240, 240, 240, 1.0), fontSize: 12),
                )
              ]),
        ),
      )
    ],
  );
}

Widget roundButton(icon, BorderRadius borderRadius, Function clicked) {
  return InkWell(
    child: Container(
      height: 30,
      width: 25,
      decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.2), borderRadius: borderRadius),
      child: Icon(
        icon,
        color: Colors.black,
        size: 15,
      ),
    ),
    onTap: () {
      clicked();
    },
  );
}

Widget providerCard(BuildContext context, provider, widget) {
  return Container(
    width: MediaQuery.of(context).size.width,
    height: MediaQuery.of(context).size.height / 4.5,
    child: Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            height: MediaQuery.of(context).size.height,
            width: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15.0),
                  bottomLeft: Radius.circular(15.0)),
              color: Color.fromRGBO(240, 3, 20, 1.0),
            ),
          ),
          SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.only(left: 5, right: 5),
                child: Text(
                  provider.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "${provider.totalAvailableItems} ${widget.type} / ",
                    style: TextStyle(
                        color: Colors.grey.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "${provider.totalGrossPrice}",
                    style: TextStyle(
                      color: Colors.grey.withOpacity(0.8),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Colors.grey,
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      text: "  ${provider.totalFinalNetPrice}",
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      children: [
                        TextSpan(
                          text: " ${'egp'.tr()}",
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                        )
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              CircleWidget(
                circle: 0,
                circleTotalCount: provider.totalItems,
                circleAvailableCount: provider.totalAvailableItems,
                size: 15.0,
                color: Colors.white,
                borderColor: Colors.white,
                spacing: 2.0,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget drugsWidget(BuildContext context, index, drugsList) {
  return Expanded(
    flex: 3,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          "${drugsList[index].name}",
          style: TextStyle(
              color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Text(
              "${drugsList[index].gross}  ",
              style: TextStyle(
                color: Colors.grey.withOpacity(0.8),
                fontSize: 14,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.lineThrough,
                decorationColor: Color.fromRGBO(240, 3, 20, 1.0),
              ),
            ),
            RichText(
              text: TextSpan(
                  text: "   ${drugsList[index].net} ",
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: " ${'egp'.tr()}",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    )
                  ]),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget servicesWidget(
    BuildContext context, List<DataServices> serviceList, index, state()) {
  return Container(
    margin: EdgeInsets.only(left: 15, right: 15),
    child: Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: Container(
        padding: EdgeInsets.all(10),
        child: ListTile(
          title: Text(
            "${serviceList[index].name}",
            style: TextStyle(
                color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          subtitle: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                "${serviceList[index].gross} ",
                style: TextStyle(
                  color: Colors.grey.withOpacity(0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Color.fromRGBO(240, 3, 20, 1.0),
                ),
              ),
              RichText(
                text: TextSpan(
                    text: "   ${serviceList[index].net}",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: " ${'egp'.tr()}",
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      )
                    ]),
              ),
            ],
          ),
          trailing: Container(
            decoration: BoxDecoration(
                color: Color.fromRGBO(240, 3, 20, 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: Color.fromRGBO(240, 3, 20, 0.8))),
            width: 30,
            height: 30,
            // child: CircularCheckBox(
            //     inactiveColor: Colors.transparent,
            //     value:  serviceList[index].check ,
            //     materialTapTargetSize: MaterialTapTargetSize.padded,
            //     onChanged: (bool value) {
            //       state();
            //     }
            // ),
          ),
        ),
      ),
    ),
  );
}

Widget providerFromMapCardWidget(
    BuildContext context, provider, widget, image) {
  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15.0),
    ),
    child: Stack(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Container(
              height: MediaQuery.of(context).size.height,
              width: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15.0),
                  bottomLeft: Radius.circular(15.0),
                ),
                color: Color.fromRGBO(240, 3, 20, 1.0),
              ),
            ),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.only(left: 5, right: 5),
                  child: Text(
                    provider.name,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "${provider.totalAvailableItems} ${widget.type} / ",
                      style: TextStyle(
                        color: Colors.grey.withOpacity(0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${provider.totalGrossPrice.toString()}",
                      style: TextStyle(
                        color: Colors.grey.withOpacity(0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: Colors.grey,
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        text: "  ${provider.totalFinalNetPrice}",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                        children: [
                          TextSpan(
                            text: " ${'egp'.tr()}",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              height: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                CircleWidget(
                  circleTotalCount: provider.totalItems,
                  circleAvailableCount: provider.totalAvailableItems,
                  size: 15.0,
                  color: Colors.white,
                  borderColor: Colors.white,
                  spacing: 2.0,
                  circle: 0,
                ),
              ],
            ),
          ],
        ),
        Positioned(
          bottom: 10,
          right: 10,
          child: Text(
            'choose'.tr(), // Corrected localization usage
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        Positioned(
          top: 22,
          right: 20,
          child: FadeInImage.assetNetwork(
            placeholder: "assets/logo.png",
            image: "$image",
            width: 20,
            height: 20,
          ),
        ),
      ],
    ),
  );
}

Widget noteWidget(BuildContext context) {
  return Center(
    child: Container(
      width: MediaQuery.of(context).size.width,
      child: Card(
        color: Colors.white,
        child: Container(
          padding: EdgeInsets.only(top: 10, bottom: 10),
          child: ListTile(
            title: Text(
              "${'checkout_note'.tr()}",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  height: 1.5),
            ),
            subtitle: Text(
              "${'checkout_note_title'.tr()}",
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            leading: Icon(Icons.favorite,
                color: Color.fromRGBO(240, 3, 20, 1.0), size: 40),
          ),
        ),
      ),
    ),
  );
}

Widget orderedItemsWidget(BuildContext context, createClaimsList) {
  return Center(
    child: Container(
      width: MediaQuery.of(context).size.width,
      child: Card(
        color: Colors.white,
        child: Container(
          margin: EdgeInsets.only(left: 10, right: 10),
          padding: EdgeInsets.only(top: 5, bottom: 5),
          child: Theme(
            data: ThemeData(
                dividerColor: Colors.white,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hintColor: Colors.black,
                iconTheme:
                    IconThemeData(color: Colors.black, size: 30, opacity: 1.0),
                fontFamily: 'Cairo'),
            child: ExpansionTile(
              title: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        "${'order_items'.tr()}",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            fontSize: 16),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "${'change'.tr()}",
                          style: TextStyle(color: Colors.red, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.room_service,
                        color: Color.fromRGBO(240, 3, 20, 1.0),
                        size: 14,
                      ),
                      Text(
                        " ${createClaimsList.length} ${'items'.tr()}",
                        textAlign: TextAlign.start,
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  )
                ],
              ),
              children: <Widget>[
                ListView.builder(
                    itemCount: createClaimsList.length,
                    shrinkWrap: true,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Column(
                        children: <Widget>[
                          Container(
                            padding:
                                EdgeInsets.only(top: 10, left: 20, right: 20),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                    flex: 3,
                                    child: Text(
                                      createClaimsList[index].name,
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 15),
                                    )),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Divider(
                            height: 1,
                            color: Colors.grey.withOpacity(0.7),
                          )
                        ],
                      );
                    })
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Widget promoCode(
    BuildContext context, Widget addPromoEditeText(), Widget redeemButton()) {
  return Container(
    padding: EdgeInsets.only(left: 5, right: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            "${'promocode'.tr()}",
            style: TextStyle(
                color: Colors.black,
                fontSize: Localizations.localeOf(context).languageCode == "ar"
                    ? 15
                    : 18,
                fontWeight: FontWeight.bold,
                height: 1.2),
          ),
          flex: 2,
        ),
        SizedBox(
          width: 5,
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
                border:
                    Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
                borderRadius: BorderRadius.all(Radius.circular(10))),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: addPromoEditeText(),
                  flex: 5,
                ),
                Expanded(
                  child: redeemButton(),
                  flex: 5,
                ),
              ],
            ),
          ),
          flex: 6,
        ),
      ],
    ),
  );
}

Widget floatingActionWidget(BuildContext context, payAmount, paymentMethod,
    grossPrice, List<dynamic> createClaimsList, String type) {
  const platform = const MethodChannel('medmisr.flutter.accept/pay');
  Future<void> _pay(paymentKey) async {
    try {
      await platform.invokeMethod('pay', {
        "lang": Localizations.localeOf(context).languageCode,
        "paymentKey": "$paymentKey"
      });
    } on PlatformException catch (e) {}
  }

  return SizedBox(
    width: MediaQuery.of(context).size.width / 1.1,
    height: MediaQuery.of(context).size.height / 14,
    child: FloatingActionButton.extended(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 2,
      onPressed: () async {
        if (paymentMethod == "${'fawry'.tr()}") {
          String? refCode = await checkoutFawry(context, payAmount);
          // showFawryDialog(context , refCode );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CheckoutPage(
                grossPrice: grossPrice,
                netPrice: payAmount,
                type: type,
                createClaimsList: createClaimsList,
                message: "${'pay_with_fawry_response'.tr()} $refCode",
              ),
            ),
          );
        } else if (paymentMethod == "${'visa_mastercard'.tr()}") {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => CheckoutPage(
          //       grossPrice: grossPrice,
          //       netPrice: payAmount.toString(),
          //       type: type,
          //       createClaimsList: createClaimsList,
          //       message: "${'pay_with_visa_response'.tr()}",
          //     ),
          //   ),
          // );
          // Ensure payAmount is parsed as double in case it has decimal points

          print(double.parse(payAmount.toString()));
          getPaymentKey(context, payAmount.toString()).then((paymentKey) async {
            FlutterPaymob.instance.payWithCard(
              context: context,
              currency: "EGP",
              // paymentKey: paymentKey,
              // Ensure payAmount is used as a double
              amount: double.parse(payAmount),
              onPayment: (response) {
                if (response.responseCode == 0) {
                  print("success 1");
                  print(response.responseCode);
                  Future.delayed(Duration(seconds: 1), () {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        backgroundColor: Colors.green,
                        content: Text(
                          "${'pay_with_visa_response'.tr()}",
                          style: TextStyle(color: Colors.white),
                        )));
                    Navigator.of(context).pop(); // Close the iFrame
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckoutPage(
                          grossPrice: grossPrice,
                          netPrice: payAmount.toString(),
                          type: type,
                          createClaimsList: createClaimsList,
                          failedMessage: null,
                          message: "${'pay_with_visa_response'.tr()}",
                        ),
                      ),
                    );
                  });
                } else {
                  print("else 2");
                  print(response.responseCode);
                  Future.delayed(Duration(seconds: 1), () {
                    Navigator.of(context).pop(); // Close the iFrame
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      backgroundColor: Colors.red,
                      content: Text(
                        "Failed Payment",
                        style: TextStyle(color: Colors.white),
                      ),
                    ));
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckoutPage(
                          grossPrice: grossPrice,
                          netPrice: payAmount.toString(),
                          type: type,
                          createClaimsList: createClaimsList,
                          failedMessage: "unsuccessfully_done" ,
                          message: "${'pay_with_visa_response_failed'.tr()}",
                        ),
                      ),
                    );
                  });
                }
              },
            );
          }).catchError((error) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error)));
            print(error);
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CheckoutPage(
                grossPrice: grossPrice,
                netPrice: payAmount,
                type: type,
                createClaimsList: createClaimsList,
                message: "${'pay_with_visa_response_failed'.tr()}",
              ),
            ),
          );
        }
      },
      label: Container(
          width: MediaQuery.of(context).size.width / 1.1,
          height: MediaQuery.of(context).size.height / 14,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            gradient: new LinearGradient(
                colors: [
                  Color.fromRGBO(240, 3, 20, 0.5),
                  Colors.redAccent[200] ?? Colors.redAccent
                ],
                begin: const FractionalOffset(0.5, 0.0),
                end: const FractionalOffset(0.0, 0.9),
                stops: [0.0, 1.0],
                tileMode: TileMode.clamp),
          ),
          child: payButtonInPay(context, payAmount, "${'pay'.tr()}")),
    ),
  );
}

Widget floatingActionWidgetItemsCheckout(
    BuildContext context, payAmount, paymentMethod, grossPrice, type) {
  Fawry _payWithFawry = Fawry();
  return SizedBox(
    width: MediaQuery.of(context).size.width / 1.1,
    height: MediaQuery.of(context).size.height / 14,
    child: FloatingActionButton.extended(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 2,
      onPressed: () async {
        if (paymentMethod == "${'fawry'.tr()}") {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          _payWithFawry.pay(
              amount: double.parse(payAmount.toString()),
              language: Localizations.localeOf(context).languageCode == "ar"
                  ? "AR"
                  : "EN");
          // launchURL("$END_POINT_API_PAYMENT/payment/callPaymentPage?api_token=${prefs.get("api_token") }&amount=${payAmount}");

          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) =>
          //         PaymentWebviewPage(url: "$END_POINT_API_PAYMENT/payment/callPaymentPage?api_token=${prefs.get("api_token") }&amount=${payAmount}" , title: AppLocalizations.of(context).tr('add_balance'), paymentMethod:paymentMethod , grossPrice: grossPrice , payAmount: payAmount, type: type,),
          //   ),
          // );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CheckoutPage(
                grossPrice: grossPrice,
                netPrice: payAmount,
              ),
            ),
          );
        }
      },
      label: Container(
          width: MediaQuery.of(context).size.width / 1.1,
          height: MediaQuery.of(context).size.height / 14,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            gradient: new LinearGradient(
                colors: [
                  Color.fromRGBO(240, 3, 20, 0.5),
                  Colors.redAccent[200] ?? Colors.redAccent
                ],
                begin: const FractionalOffset(0.5, 0.0),
                end: const FractionalOffset(0.0, 0.9),
                stops: [0.0, 1.0],
                tileMode: TileMode.clamp),
          ),
          child: payButtonInPay(context, payAmount, "${'pay'.tr()}")),
    ),
  );
}

Widget medicineWidget(
    BuildContext context, List<DrugsData> drugList, index, changeStatus) {
  return Card(
    margin: EdgeInsets.only(top: 10),
    child: Container(
      padding: EdgeInsets.only(left: 15, right: 15),
      child: ListTile(
        contentPadding: EdgeInsets.all(0.0),
        title: Text(
          drugList[index].name ?? "UnKnown",
          style: TextStyle(
              fontSize: 15, color: Colors.black, fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            RichText(
              text: TextSpan(
                text: "${drugList[index].net ?? '0'} ",
                // Provide default value if null
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: " ${'egp'.tr()} ",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        trailing: InkWell(
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          child: drugList[index].add == true
              ? Container(
                  width: 25,
                  height: 25,
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Icon(Icons.remove, color: Colors.white),
                )
              : Container(
                  width: 25,
                  height: 25,
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Icon(Icons.add, color: Colors.white),
                ),
          onTap: () {
            changeStatus();
          },
        ),
      ),
    ),
  );
}

launchURL(String url) async {
  String URL = '$url';
  if (await canLaunch(url)) {
    await launch(url);
  } else {
    throw 'Could not launch $url';
  }
}

Widget serviceWidget(BuildContext context, servicesList, index, changeStatus) {
  return Card(
    margin: EdgeInsets.only(top: 10),
    child: Container(
      padding: EdgeInsets.only(left: 15, right: 15),
      child: ListTile(
        contentPadding: EdgeInsets.all(0.0),
        title: Text(
          servicesList[index].name,
          style: TextStyle(
            fontSize: 15,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: InkWell(
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          child: servicesList[index].add == true
              ? Container(
                  width: 25,
                  height: 25,
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Icon(
                    Icons.remove,
                    color: Colors.white,
                  ))
              : Container(
                  width: 25,
                  height: 25,
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Icon(
                    Icons.add,
                    color: Colors.white,
                  )),
          onTap: () {
            changeStatus();
          },
        ),
      ),
    ),
  );
}

Widget choose(
    BuildContext context, loadAssets, captureImage, imagesFromCamera, images) {
  return Container(
    margin: EdgeInsets.only(left: 50, right: 50),
    child: Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 1,
            child: InkWell(
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: () {
                if ((imagesFromCamera.length + images.length) == 5) {
                  // Use SnackBar instead of Toast
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('images_limit'
                          .tr()), // Easy Localization's tr() method
                      duration: Duration(seconds: 3),
                    ),
                  );
                } else {
                  captureImage();
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 3.0,
                          spreadRadius: 0.0,
                        ),
                      ],
                    ),
                    child: Icon(Icons.camera, color: Colors.red, size: 30),
                  ),
                  SizedBox(height: 10),
                  Text('camera'.tr(), textAlign: TextAlign.right),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: InkWell(
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: () {
                if ((imagesFromCamera.length + images.length) == 5) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('لا يمكنك أضافة أكثر من 5 صور'),
                      // Direct Arabic string
                      duration: Duration(seconds: 3),
                    ),
                  );
                } else {
                  loadAssets();
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 3.0,
                          spreadRadius: 0.0,
                        ),
                      ],
                    ),
                    child: Icon(Icons.image, color: Colors.red, size: 30),
                  ),
                  SizedBox(height: 10),
                  Text('gallery'.tr(), textAlign: TextAlign.right),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void showFawryDialog(BuildContext context, String refCode) {
  Dialog simpleDialog = Dialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.0),
    ),
    child: Container(
      width: MediaQuery.of(context).size.width / 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(15.0),
            child: Text(
              "${'fawry_message'.tr()} $refCode",
              style: TextStyle(color: Colors.black, fontSize: 15),
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                MaterialButton(
                  color: Colors.transparent,
                  highlightColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  elevation: 0,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'okay'.tr(),
                    style: TextStyle(fontSize: 18.0, color: Colors.grey),
                  ),
                ),
                MaterialButton(
                  color: Colors.red,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: refCode));

                    // Use SnackBar instead of Toast
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'copied'.tr()), // Easy Localization's tr() method
                        duration: Duration(
                            seconds: 3), // Equivalent to Toast.LENGTH_LONG
                      ),
                    );
                  },
                  child: Text(
                    'copy'.tr(),
                    style: TextStyle(fontSize: 18.0, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  showDialog(context: context, builder: (BuildContext context) => simpleDialog);
}

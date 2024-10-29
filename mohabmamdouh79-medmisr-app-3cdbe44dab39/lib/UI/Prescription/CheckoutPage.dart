import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

class CheckoutPage extends StatefulWidget {
  final String? title;
  final String? grossPrice;
  final String? netPrice;
  final List<dynamic>? createClaimsList;
  final String? type;
  final String? message;

  const CheckoutPage({
    Key? key,
    this.title,
    this.grossPrice,
    this.netPrice,
    this.createClaimsList,
    this.type,
    this.message,
  }) : super(key: key);

  @override
  _CheckoutPageState createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  @override
  void initState() {
    super.initState();
    if (widget.type == "drugs" && widget.createClaimsList != null) {
      createClaimFromDrugsList(context, widget.createClaimsList!.cast<DrugsData>());
    } else if (widget.createClaimsList != null) {
      createClaimFromServicesList(context, widget.createClaimsList!.cast<DataServices>());
    }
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
      body: Container(
        decoration: const BoxDecoration(
          color: Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(25),
            topLeft: Radius.circular(25),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            buildCardContent(),
            const SizedBox(height: 5),
            buildGoHomeButton(),
          ],
        ),
      ),
    );
  }

  Widget buildCardContent() {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.check_circle_outline,
                  size: 100,
                  color: Colors.redAccent,
                ),
                Text(
                  tr('successfully_done'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.message != null && widget.message!.isEmpty)
                  Text(
                    "${tr('you_saved')} ${(double.parse(widget.grossPrice ?? '0') - double.parse(widget.netPrice ?? '0')).abs().toStringAsFixed(2)} ${tr('pound')}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.withOpacity(0.8),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  widget.message ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.message != null && widget.message!.isEmpty)
                  Text(
                    "${tr('after_payment_text1')} ${widget.netPrice} ${tr('pound')}  ${tr('after_payment_text2')}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: Colors.blueGrey),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildGoHomeButton() {
    return InkWell(
      onTap: () async {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setStringList("type", []);
        await prefs.setStringList("category_id", []);
        await prefs.setStringList("provider_id", []);
        Navigator.of(context).pushNamedAndRemoveUntil(
            '/HomePage', (Route<dynamic> route) => false);
      },
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width,
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Text(
                tr('go_home'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color.fromRGBO(240, 3, 20, 1.0),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

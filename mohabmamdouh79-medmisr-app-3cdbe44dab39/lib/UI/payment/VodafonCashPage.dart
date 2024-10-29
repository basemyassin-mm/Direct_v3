import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:io';

class VodafonCashPage extends StatefulWidget {
  VodafonCashPage({Key? key, required this.url}) : super(key: key);
  final String url;

  @override
  _VodafonCashPageState createState() => _VodafonCashPageState();
}

class _VodafonCashPageState extends State<VodafonCashPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (data) {
            if (data.contains("fallbackPaymentSuccess")) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(tr('successfully_payment_done'))));
              // Handle successful payment
            } else if (data.contains("fallbackPaymentFailed")) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text("لقد فشلت عملية الشحن ")));
              Navigator.pop(context);
            }
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => Future.value(false),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            tr('add_balance'),
            textAlign: TextAlign.center,
          ),
        ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}
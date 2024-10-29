import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebviewPage extends StatefulWidget {
  PaymentWebviewPage(
      {Key? key,
        this.url,
        this.title,
        this.paymentMethod,
        this.grossPrice,
        this.payAmount,
        this.from,
        this.createClaimsList,
        this.type})
      : super(key: key);
  final String? url;
  final String? title;
  final String? paymentMethod;
  final String? grossPrice;
  final String? payAmount;
  final String? from;
  final List<dynamic>? createClaimsList;
  final String? type;

  @override
  _PaymentWebviewPageState createState() => _PaymentWebviewPageState();
}

class _PaymentWebviewPageState extends State<PaymentWebviewPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url!));

    // Listening to URL changes
    _controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (data) {
          if (data.contains("fallbackPaymentSuccess")) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(tr("successfully_payment_done"))));
            if (widget.from == "addamount") {
              Navigator.pop(context);
              Navigator.of(context).pushNamedAndRemoveUntil(
                  '/HomePage', (Route<dynamic> route) => false);
            } else {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckoutPage(
                    grossPrice: widget.grossPrice,
                    netPrice: widget.payAmount,
                    title: tr('add_balance'),
                    createClaimsList: widget.createClaimsList,
                    type: widget.type,
                  ),
                ),
              );
            }
          } else if (data.contains("fallbackPaymentFailed")) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr("لقد فشلت عملية الشحن"))));
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          tr('add_balance'),
          textAlign: TextAlign.center,
        ),
      ),
      body: WebViewWidget(
        controller: _controller,

      ),
    );
  }
}

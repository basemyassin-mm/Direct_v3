import 'package:directapp/UTILs/CreditCard/credit_card_form.dart';
import 'package:directapp/UTILs/CreditCard/credit_card_model.dart';
import 'package:directapp/UTILs/CreditCard/credit_card_widget.dart';
import 'package:flutter/material.dart';

class PayWithVisaPage extends StatefulWidget {
  PayWithVisaPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _PayWithVisaPageState createState() => _PayWithVisaPageState();
}

class _PayWithVisaPageState extends State<PayWithVisaPage> {
  String cardNumber = "", expiryDate = "", cvvCode = "", cardHolderName = "";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "أضف الفيزا",
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color.fromRGBO(220, 220, 220, 1.0)),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            CreditCardWidget(
              cardNumber: cardNumber,
              expiryDate: expiryDate,
              cardHolderName: cardHolderName,
              cvvCode: cvvCode,
              cardBgColor: Colors.blue,
              showBackView: false, //true when you want to show cvv(back) view
            ),
            CreditCardForm(
              themeColor: Colors.red,
              onCreditCardModelChange: (CreditCardModel data) {
                setState(() {
                  cardNumber = data.cardNumber;
                  expiryDate = data.expiryDate;
                  cardHolderName = data.cardHolderName;
                  cvvCode = data.cvvCode;
                });
              },
            ),
            SizedBox(
              height: 50,
            ),
            InkWell(
              child: Center(
                child: Container(
                    height: 55,
                    width: MediaQuery.of(context).size.width / 2,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        color: Color.fromRGBO(240, 3, 20, 1.0)),
                    child: Center(
                      child: Text(
                        'أرسال',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    )),
              ),
              onTap: () async {
                if (cardNumber.isEmpty ||
                    cardHolderName.isEmpty ||
                    cvvCode.isEmpty ||
                    expiryDate.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("من فضلك تأكد من أدخال بياناتك مجددا")));
                } else if (cardNumber.isEmpty &&
                    cardHolderName.isEmpty &&
                    cvvCode.isEmpty &&
                    expiryDate.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("من فضلك تأكد من أدخال بياناتك مجددا")));
                } else if (!(cardNumber.replaceAll(" ", "").length == 16)) {
                  print(cardNumber.length);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("تأكد أن رقم الكارت 16 رقم")));

                } else if (!(cvvCode.length == 3)) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("تأكد من أدخال الCVV")));
                } else if (!(expiryDate.length == 5)) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("من فضلك تأكد من أدخال الExpiry Date")));
                } else if (!(cardHolderName.split(" ").length == 3)) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("من فضلك تأكد من أدخال الcard holder بشكل صحيح")));
                } else {
                  print(cardHolderName);
                  print(cardNumber);
                  print(expiryDate.split("/")[1]);
                  print(expiryDate.split("/")[0]);
                  print(cvvCode);
                }
              },
              borderRadius: BorderRadius.circular(5),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:directapp/UTILs/CreditCard/credit_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:directapp/UTILs/CreditCard/credit_card_model.dart';

class CreditCardForm extends StatefulWidget {
  const CreditCardForm({
     Key? key,
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
    this.cvvCode,
    required this.onCreditCardModelChange,
    this.themeColor = Colors.blue,
    this.textColor = Colors.black,
    this.cursorColor,
  }) : super(key: key);

  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;
  final String? cvvCode;
  final void Function(CreditCardModel) onCreditCardModelChange;
  final Color themeColor;
  final Color textColor;
  final Color ?cursorColor;

  @override
  _CreditCardFormState createState() => _CreditCardFormState();
}

class _CreditCardFormState extends State<CreditCardForm> {
  late String cardNumber;
  late String expiryDate;
  late String cardHolderName;
  late String cvvCode;
  bool isCvvFocused = false;

  late void Function(CreditCardModel) onCreditCardModelChange;
  late CreditCardModel creditCardModel;

  final MaskedTextController _cardNumberController =
  MaskedTextController(mask: '0000 0000 0000 0000');
  final TextEditingController _expiryDateController =
  MaskedTextController(mask: '00/00');
  final TextEditingController _cardHolderNameController =
  TextEditingController();
  final TextEditingController _cvvCodeController =
  MaskedTextController(mask: '000');

  FocusNode cvvFocusNode = FocusNode();

  void textFieldFocusDidChange() {
    creditCardModel.isCvvFocused = cvvFocusNode.hasFocus;
    onCreditCardModelChange(creditCardModel);
  }

  void createCreditCardModel() {
    cardNumber = widget.cardNumber ?? '';
    expiryDate = widget.expiryDate ?? '';
    cardHolderName = widget.cardHolderName ?? '';
    cvvCode = widget.cvvCode ?? '';

    creditCardModel = CreditCardModel(
        cardNumber, expiryDate, cardHolderName, cvvCode, isCvvFocused);
  }

  @override
  void initState() {
    super.initState();

    createCreditCardModel();

    onCreditCardModelChange = widget.onCreditCardModelChange;

    cvvFocusNode.addListener(textFieldFocusDidChange);

    _cardNumberController.addListener(() {
      setState(() {
        cardNumber = _cardNumberController.text;
        creditCardModel.cardNumber = cardNumber;
        onCreditCardModelChange(creditCardModel);
      });
    });

    _expiryDateController.addListener(() {
      setState(() {
        expiryDate = _expiryDateController.text;
        creditCardModel.expiryDate = expiryDate;
        onCreditCardModelChange(creditCardModel);
      });
    });

    _cardHolderNameController.addListener(() {
      setState(() {
        cardHolderName = _cardHolderNameController.text;
        creditCardModel.cardHolderName = cardHolderName;
        onCreditCardModelChange(creditCardModel);
      });
    });

    _cvvCodeController.addListener(() {
      setState(() {
        cvvCode = _cvvCodeController.text;
        creditCardModel.cvvCode = cvvCode;
        onCreditCardModelChange(creditCardModel);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        primaryColor: widget.themeColor.withOpacity(0.8),
        primaryColorDark: widget.themeColor,
      ),
      child: Form(
        child: Column(
          children: <Widget>[
            Card(
              margin:  EdgeInsets.only(left: 5 , right: 5),
              elevation: 0,
              color: Colors.white,
              shape: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1)),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                margin: const EdgeInsets.only(left: 16, top: 16, right: 16),
                child: TextFormField(
                  controller: _cardNumberController,
                  cursorColor: widget.cursorColor ?? widget.themeColor,
                  style: TextStyle(
                    color: widget.textColor,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Card number',
                    hintText: 'xxxx xxxx xxxx xxxx',
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
              ),
            ),

            Row(
              children: <Widget>[
                Expanded(
                  child:
                  Card(
                    margin:  EdgeInsets.only(left: 5 , right: 5),
                    elevation: 0,
                    color: Colors.white,
                    shape: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1)),
                    child:
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      margin: const EdgeInsets.only(left: 16, top: 8, right: 16),
                      child: TextFormField(
                        controller: _expiryDateController,
                        cursorColor: widget.cursorColor ?? widget.themeColor,
                        style: TextStyle(
                          color: widget.textColor,
                        ),
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            labelText: 'Expired Date',
                            hintText: 'MM/YY'),
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                      ),
                    ),),
                  flex: 1,
                ),
                Expanded(child:
                Card(
                  margin:  EdgeInsets.only(left: 5 , right: 5),
                  elevation: 0,
                  color: Colors.white,
                  shape: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1)),
                  child:
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    margin: const EdgeInsets.only(left: 16, top: 8, right: 16),
                    child: TextField(
                      focusNode: cvvFocusNode,
                      controller: _cvvCodeController,
                      cursorColor: widget.cursorColor ?? widget.themeColor,
                      style: TextStyle(
                        color: widget.textColor,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        labelText: 'CVV',
                        hintText: 'XXX',
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onChanged: (String text) {
                        setState(() {
                          cvvCode = text;
                        });
                      },
                    ),
                  ),), flex: 1,)],),
            Card(
              margin:  EdgeInsets.only(left: 5 , right: 5),
              elevation: 0,
              color: Colors.white,
              shape: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1)),
              child:
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                margin: const EdgeInsets.only(left: 16, top: 8, right: 16),
                child: TextFormField(
                  controller: _cardHolderNameController,
                  cursorColor: widget.cursorColor ?? widget.themeColor,
                  style: TextStyle(
                    color: widget.textColor,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Card Holder',
                  ),
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
              ),)
          ],
        ),
      ),
    );
  }
}

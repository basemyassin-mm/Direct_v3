import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/Validations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';

class AddMobile extends StatefulWidget {
  AddMobile({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _AddMobileState createState() => _AddMobileState();
}

class _AddMobileState extends State<AddMobile> {
  TextEditingController _phoneController = new TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              height: MediaQuery.of(context).size.height / 4,
            ),
            Text(
              tr('add_your_mobile'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 25,
              ),
            ),
            SizedBox(
              height: 40,
            ),
            phoneCard(),
            SizedBox(
              height: 30,
            ),
            _isLoading
                ? CircularProgressIndicator() // Show loader when loading
                : InkWell(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      offset: Offset(0.0, 0.0),
                      blurRadius: 2.5,
                    ),
                  ],
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: Text(
                  tr('send'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: 15,
                  ),
                ),
              ),
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: () {
                if (phoneNumberValidate(_phoneController.text)) {
                  setState(() {
                    _isLoading = true;
                  });
                  forgetPassword(context, _phoneController.text)
                      .then((_) {
                    setState(() {
                      _isLoading = false;
                    });
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(tr('check_mobile')),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget phoneCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.grey.withOpacity(0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _phoneController,
              maxLength: 11,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                border: InputBorder.none,
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
                hintText: tr('mobile'),
                counterText: "",
              ),
            ),
          ),
          SizedBox(width: 10),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 5),
            child: Container(
              width: 2,
              height: 50,
              color: Colors.grey.withOpacity(0.1),
            ),
          ),
          SizedBox(width: 10),
          Text(
            "🇪🇬  ",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          SizedBox(width: 20, height: 55),
        ],
      ),
    );
  }
}

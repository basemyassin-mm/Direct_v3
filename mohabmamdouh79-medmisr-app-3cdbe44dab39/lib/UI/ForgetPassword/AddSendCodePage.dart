import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AddSendCodePage extends StatefulWidget {
  AddSendCodePage({Key? key,  this.mobile}) : super(key: key);
  final String? mobile;

  @override
  _AddSendCodePageState createState() => _AddSendCodePageState();
}

class _AddSendCodePageState extends State<AddSendCodePage> {
  late String verificationCode;
  bool _isLoading = false; // Boolean to show loading indicator

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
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
            SizedBox(height: MediaQuery.of(context).size.height / 4),
            Text(
              tr('we_send_code'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 18,
              ),
            ),
            Text(
              widget.mobile!,
              style: TextStyle(
                color: Color.fromRGBO(240, 3, 20, 1.0).withOpacity(0.8),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            InkWell(
              child: Text(
                tr('edit_mobile'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: () {
                Navigator.pop(context);
              },
            ),
            SizedBox(height: 20),
            Container(
              child: TextField(
                onChanged: (val) {
                  verificationCode = val;
                  if (verificationCode.length == 5) {
                    FocusScopeNode currentFocus = FocusScope.of(context);
                    if (!currentFocus.hasPrimaryFocus) {
                      currentFocus.unfocus();
                    }
                    _verifyCode(context, verificationCode, widget.mobile!);
                  }
                },
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                maxLines: 1,
                cursorColor: Colors.black,
                keyboardType: TextInputType.number,
                maxLength: 5,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13.0),
                    borderSide: BorderSide(
                      color: Colors.grey.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13.0),
                    borderSide: BorderSide(
                      color: Colors.grey.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  hintText: "00000",
                  counterText: '',
                  contentPadding: EdgeInsets.only(top: 15, bottom: 15),
                ),
              ),
            ),
            SizedBox(height: 20),
            if (_isLoading)
              Center(child: CircularProgressIndicator()) // Show loader when processing
          ],
        ),
      ),
    );
  }

  Future<void> _verifyCode(BuildContext context, String verificationCode, String mobile) async {
    setState(() {
      _isLoading = true; // Show loading
    });

    // Call the API to verify the code
    await forgetPasswordCodeConfirm(context, verificationCode, mobile);

    setState(() {
      _isLoading = false; // Hide loading
    });

    // Show Snackbar on success or error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('verification_successful'))),
    );
  }
}

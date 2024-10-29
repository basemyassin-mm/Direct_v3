import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AddNewPassword extends StatefulWidget {
  AddNewPassword({Key? key, this.token}) : super(key: key);
  final String? token;

  @override
  _AddNewPasswordState createState() => _AddNewPasswordState();
}

class _AddNewPasswordState extends State<AddNewPassword> {
  String _newPassword = "";
  String _repeatedPassword = "";
  bool _isLoading = false; // Boolean to show loader

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(tr('change_password')),
        backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              SizedBox(height: 50),
              Text(
                tr('new_password'),
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              SizedBox(height: 10),
              newPasswordCard(),
              SizedBox(height: 30),
              Text(
                tr('retype_password'),
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              SizedBox(height: 10),
              repeatPasswordCard(),
              SizedBox(height: 50),
              _isLoading
                  ? Center(child: CircularProgressIndicator()) // Show loading indicator when processing
                  : InkWell(
                child: Center(
                  child: Container(
                    height: 55,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15.0),
                      color: Color.fromRGBO(240, 3, 20, 1.0),
                    ),
                    child: Center(
                      child: Text(
                        tr('save'),
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ),
                ),
                onTap: () async {
                  if (_newPassword.isEmpty || _repeatedPassword.isEmpty) {
                    _showSnackbar(context, tr('check_fields'));
                  } else if (_newPassword != _repeatedPassword) {
                    _showSnackbar(context, tr('make_sure_password'));
                  } else {
                    var connectivityResult = await Connectivity().checkConnectivity();
                    if (connectivityResult == ConnectivityResult.mobile ||
                        connectivityResult == ConnectivityResult.wifi) {
                      _changePassword(context);
                    } else {
                      _showSnackbar(context, tr('error'));
                    }
                  }
                },
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget newPasswordCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 5,
            child: TextField(
              onChanged: (val) {
                _newPassword = val;
              },
              obscureText: true,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                hintText: '****',
              ),
            ),
          ),
          SizedBox(width: 5),
        ],
      ),
    );
  }

  Widget repeatPasswordCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 5,
            child: TextField(
              onChanged: (val) {
                _repeatedPassword = val;
              },
              obscureText: true,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                hintText: '****',
              ),
            ),
          ),
          SizedBox(width: 5),
        ],
      ),
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    await changeForgottenPassword(context, widget.token!, _newPassword);

    setState(() {
      _isLoading = false;
    });
  }

  void _showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

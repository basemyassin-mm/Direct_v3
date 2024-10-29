
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class BlankPage extends StatefulWidget {
  BlankPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _BlankPageState createState() => _BlankPageState();
}


class _BlankPageState extends State<BlankPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Timer(Duration(milliseconds: 500), () {
      Navigator.pop(context);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
      SpinKitFadingCircle(
      color: Colors.black,
        size: 50.0,
      ),
          Container(
            child: Center(
              child: Text("أنتظر" , style: TextStyle(color: Colors.black , fontSize: 15 , fontWeight: FontWeight.bold),),
            ),
          ),
        ],

      ),
    );
  }
}

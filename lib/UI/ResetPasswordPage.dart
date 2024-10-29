import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ResetPasswordPage extends StatefulWidget {
  ResetPasswordPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _ResetPasswordPageState createState() => _ResetPasswordPageState();
}


class _ResetPasswordPageState extends State<ResetPasswordPage> {
  String _oldPassword = "";
  String _newPassword = "";
  String _repeatedPassword = "";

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
          title: Text(tr('change_password')),
          backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Container(
            margin: EdgeInsets.only(left: 20 , right: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(height: 50,),
                Text(tr('old_password') , style: TextStyle(color: Colors.grey, fontSize:14 ),),
                SizedBox(height: 10,),
                oldPasswordCard(),
                SizedBox(height: 30,),
                Text(tr('new_password'), style: TextStyle(color: Colors.grey, fontSize:14 ),),
                SizedBox(height: 10,),
                newPasswordCard(),
                SizedBox(height: 30,),
                Text(tr('retype_password'), style: TextStyle(color: Colors.grey, fontSize:14 ),),
                SizedBox(height: 10,),
                repeatPasswordCard(),
                SizedBox(height: 50,),
                InkWell(
                  child:Center(
                    child:Container(
                        height:  55,
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15.0) , color: Color.fromRGBO(240,3,20 , 1.0)),
                        child:Center( child:  Text(tr('save') , style: TextStyle(color: Colors.white , fontSize: 18),), )
                    ) ,
                  ),
                  onTap: () async{
                    if(_oldPassword.isEmpty == true){
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('check_fields')}")));
                    }else if(_newPassword.isEmpty){
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('check_fields')}")));
                    }else if(_repeatedPassword.isEmpty){
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('check_fields')}")));
                    }else if(!(_newPassword == _repeatedPassword)){
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('make_sure_password')}")));
                    }else{
                      var connectivityResult = await (Connectivity().checkConnectivity());
                      if (connectivityResult == ConnectivityResult.mobile) {
                        resetPassword(context , _oldPassword , _newPassword);
                      } else if (connectivityResult == ConnectivityResult.wifi) {
                        resetPassword(context , _oldPassword , _newPassword);

                      }else{

                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('no_internet')}")));
                      }
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                ) ,
              ],

            ),
          ),
        ),
    );
  }


  Widget oldPasswordCard(){
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1 ,) , borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child:
          TextField(
            onChanged: (val) {
              _oldPassword = val;
            },
            obscureText: true,
            style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold),
            maxLines: 1,
            decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(left: 20 ,  top: 15 , bottom: 15 ,right: 20),
                hintText: '****'
            ),
          ),
            flex: 5,
          ),
          SizedBox(width: 5,)
        ],
      ),
    );
  }


  Widget newPasswordCard(){
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1 ,) , borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child:
          TextField(
            onChanged: (val) {
              _newPassword = val;
            },
            obscureText: true,
            style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold),
            maxLines: 1,
            decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(left: 20 ,  top: 15 , bottom: 15 ,right: 20),
                hintText: '****'
            ),
          ),
            flex: 5,
          ),
          SizedBox(width: 5,)
        ],
      ),
    );
  }



  Widget repeatPasswordCard(){
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1 ,) , borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child:
          TextField(
            onChanged: (val) {
              _repeatedPassword = val;
            },
            obscureText: true,
            style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold),
            maxLines: 1,
            decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(left: 20 ,  top: 15 , bottom: 15 ,right: 20),
                hintText: '****'
            ),
          ),
            flex: 5,
          ),
          SizedBox(width: 5,)
        ],
      ),
    );
  }
}

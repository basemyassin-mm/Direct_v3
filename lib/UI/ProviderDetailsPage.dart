
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProviderDetailsPage extends StatefulWidget {
  ProviderDetailsPage({Key? key, this.branchPhone , this.phone , this.title , this.address , this.long , this.lat}) : super(key: key);
  final String? branchPhone;
  final String? phone;
  final String? title;
  final String? address;
  final String? lat;
  final String? long;

  @override
  _ProviderDetailsPageState createState() => _ProviderDetailsPageState();
}


class _ProviderDetailsPageState extends State<ProviderDetailsPage> {

  @override
  void initState() {
   
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar( centerTitle: true ,title:  Text(widget.title!,  textAlign: TextAlign.center, style: TextStyle(color: Colors.white   , fontWeight: FontWeight.bold )),),
        body: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(10),
            child: Center(
              child: Card(
                child: Container(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Text(widget.address! , textAlign: TextAlign.center, style: TextStyle(color: Colors.black , fontSize: 15 , ),),
                      SizedBox(height: 10,),
                      widget.branchPhone  == null ? Container() :
                      ListTile(
                        trailing: Container(
                          child: Icon(Icons.call , color: Colors.white,) ,
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(shape: BoxShape.circle , color: Color.fromRGBO(240,3,20 , 1.0)),
                        ),
                        title: Text(tr('mobile') ,style: TextStyle(color: Color.fromRGBO(240,3,20 , 1.0) , fontWeight: FontWeight.bold , fontSize: 14),),
                        subtitle: Text(widget.branchPhone! ),
                        onTap: () async {
                          await launch("tel://${widget.branchPhone}");
                        },
                      ),
                      SizedBox(height: 10,),

                      Divider(height: 1, color: Colors.grey.withOpacity(0.5),),
                      widget.phone == null ? Container() :
                      ListTile(
                        trailing: Container(
                          child: Icon(Icons.whatshot , color: Colors.white,) ,
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(shape: BoxShape.circle , color: Color.fromRGBO(240,3,20 , 1.0)),
                        ),
                        title: Text(tr('hotline') ,style: TextStyle(color: Color.fromRGBO(240,3,20 , 1.0) , fontWeight: FontWeight.bold , fontSize: 14),),
                        subtitle: Text(widget.phone ! ,),
                        onTap: () async {
                          await launch("tel://${widget.phone}");
                        },
                      ),
                      SizedBox(height: 5,),
                      ListTile(
                        trailing: Container(
                          child: Icon(Icons.my_location , color: Colors.white,) ,
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(shape: BoxShape.circle , color: Color.fromRGBO(240,3,20 , 1.0)),
                        ),
                        title: Text(tr('directions') ,style: TextStyle(color: Color.fromRGBO(240,3,20 , 1.0) , fontWeight: FontWeight.bold , fontSize: 14),),
                        onTap: () async {
                          String googleUrl = 'https://www.google.com/maps/search/?api=1&query=${widget.lat},${widget.long}';

                          await launch("$googleUrl");
                        },
                      ),
                    ],

                  ),
                ),
              ),
            ),
          ),
        ),
    );
  }
}

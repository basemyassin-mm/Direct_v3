
import 'dart:async';
import 'dart:convert';
import 'package:directapp/Model/AddressProvider.dart';
import 'package:directapp/UI/Address/AddressModel.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddressPage extends StatefulWidget {
  AddressPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _AddressPageState createState() => _AddressPageState();
}




class _AddressPageState extends State<AddressPage> {

  late AddressProvider addressProvider ;
  @override
  void initState() {
    getInfo(context);
  }
  @override
  Widget build(BuildContext context) {
    addressProvider = Provider.of<AddressProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(left: 20 , right: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(tr('Address') ,  style: TextStyle(fontSize: 25 , color: Colors.black , fontWeight: FontWeight.bold ),),
              SizedBox(height: 10,),
              addressProvider.getAddedAddressList() == null ?
                  Container(height: 200,child: Center(child: CircularProgressIndicator(),))
                  :
              ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: addressProvider.getAddedAddressList().length,
                  itemBuilder: (context , index){
                    return Container(
                        color: Colors.grey.withOpacity(0.1),
                        padding: EdgeInsets.all(15),
                        margin: EdgeInsets.only(bottom: 10),
                      key: Key("$index"),
                      child: addressProvider.getAddedAddressList()[index].delete  ? Container(): Row(
                        key: Key("$index"),
                        children: [
                          Expanded(
                            flex: 5,
                            child: Container(

                              child: Text("${addressProvider.getAddedAddressList()[index].street}" ,  style: TextStyle(fontSize: 17 , color: Colors.black , fontWeight: FontWeight.bold ),),
                            ),
                          ),

                          Expanded(
                            flex: 1,
                            child: InkWell(
                              child: Icon(Icons.delete , color: Colors.black, size: 25,),
                              onTap: () async {
                                print( "${addressProvider.getAddedAddressList()[index].id}");
                                SharedPreferences prefs = await SharedPreferences.getInstance();


                                deleteAdressesEndPoint(api_token:  prefs.getString('api_token')! , id: addressProvider.getAddedAddressList()[index].id  , context: context);


                                setState(() {
                                  addressProvider.getAddedAddressList()[index].delete = true;
                                  addressProvider.getAddedAddressList().removeAt(index);
                                });
                              },
                            ),
                          )
                        ],

                      )
//                      addressCard(
//                          "${addressProvider.getAddedAddressList()[index].street}",
//                          "${addressProvider.getAddedAddressList()[index].id}",
//                          index
//                      ),
                    );
                  }
              ),
              Center(child: addAddress())

            ],

          ),
        ),
      ),
    );
  }
//
//  Widget addressCard(String addressName , String id , int index){
//    return
//  }

  Widget addAddress(){
    return InkWell(
      onTap: (){
        Navigator.pushReplacementNamed(context, "/AddAddressPage");
      },
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.only(left: 15 , right: 15 , top: 20 , bottom: 20),
        margin: EdgeInsets.only(bottom: 10),
        color: Colors.grey.withOpacity(0.08),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add , size: 35,),
            SizedBox(height: 5,),
            Text(tr('add_address') ,  style: TextStyle(fontSize: 17 , color: Colors.black.withOpacity(0.5) , fontWeight: FontWeight.bold ),),
          ],
        )
      ),
    );
  }

  Future getInfo(BuildContext context) async {
    // TODO: implement initState


    SharedPreferences prefs = await SharedPreferences.getInstance();

    infoEndPoint(context ,  prefs.getString('api_token')! , "").then((response){
      List<AddressModel> list = [];
      if(response!.statusCode.toString().contains("200") == true){
        //print(response.body);
        for(int i =0; i < json.decode(response.body)['user']['addresses'].length; i++){
          list.add(AddressModel(
              street:  json.decode(response.body)['user']['addresses'][i]['street'],
              id: json.decode(response.body)['user']['addresses'][i]['id'] ));

        }
        addressProvider.setAddAddressList(list);


      }else if(response.statusCode.toString().contains("401") == true){
      }else{
        print(response.body);
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(json.decode(response.body)['message'])));
      }
    });
  }

}

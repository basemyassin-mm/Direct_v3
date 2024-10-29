
import 'dart:async';
import 'dart:convert';
import 'package:directapp/Model/AddressProvider.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FilterCitiesWidget extends StatefulWidget {
  FilterCitiesWidget({Key? key , this.type , this.district , this.lang}) : super(key: key);

  final TextEditingController? type , district;
  final String? lang;

  @override
  _FilterCitiesWidgetState createState() => _FilterCitiesWidgetState();
}


class _FilterCitiesWidgetState extends State<FilterCitiesWidget> {
 late  AddressProvider addressProvider;
  @override
  void initState() {
  }
  @override
  Widget build(BuildContext context) {
    addressProvider = Provider.of<AddressProvider>(context);
    return  Center(
        child: Card(
            margin: EdgeInsets.only(right: 50, left: 50, top: 20, bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  margin: EdgeInsets.all(10.0),
                  elevation: 0,
                  color: Colors.grey.withOpacity(0.07) ,
                  shape: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.07) , width: 1 ,) , borderRadius: BorderRadius.circular(5)),
                  child: TextFormField(
                    onChanged: (text){
                      print(text);
                      addressProvider.filterCitiesList(text , widget.lang!);
                    },
                    minLines: 1,
                    style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold),
                    maxLines: 1,
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.only(left: 15 ,  top: 12 , bottom: 12 , right: 15),
                        hintText:  tr('type_to_search'),
                        hintStyle: TextStyle(color: Colors.grey),
                      prefixIcon: Icon(Icons.search)
                    ),
                  ),
                ),
                SingleChildScrollView(
                  child: Container(
                    height: 400,
                    child: addressProvider.getCitiesList().length == 0 ?
                          Center(child: Text(tr('no_data')),)
                        : ListView.builder(
                        shrinkWrap: true,
                        physics: BouncingScrollPhysics(),
                        itemCount: addressProvider.getCitiesList().length,
                        itemBuilder: (BuildContext context, int index) {
                          return InkWell(
                            onTap: (){
                              addressProvider.setDistrictId(null);
                              widget.district!.text = "";
                              addressProvider.setCityId(addressProvider.getCitiesList()[index]['id']);
                              addressProvider.setGovernmentsId(addressProvider.getCitiesList()[index]['governorate_id']);
                              widget.type!.text =  Localizations.localeOf(context).languageCode == "ar" ? addressProvider.getCitiesList()[index]['name']['ar'] :  addressProvider.getCitiesList()[index]['name']['en'];
                              addressProvider.resetCitiesList();
                              Navigator.pop(context);
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                SizedBox(height: 10,),
                                Padding(
                                  padding: EdgeInsets.only(right: 20, left: 20),
                                  child: Text("${  Localizations.localeOf(context).languageCode == "ar" ? addressProvider.getCitiesList()[index]['name']['ar'] :  addressProvider.getCitiesList()[index]['name']['en']}",
                                    style: TextStyle(color: Colors.black),),
                                ),
                                SizedBox(height: 10,),
                                Divider(height: 0.5, color: Colors.grey,)
                              ],
                            ),
                          );
                        }
                    ),
                  ),
                ),
              ],
            )
        ),
      

    );
  }

}

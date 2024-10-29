import 'dart:async';

import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/ChooseDrugsProviderFromMap.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ServicePage/ChooseServicesProviderFromMap.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:easy_listview_l7/easy_listview_l7.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';




class ServicesPage extends StatefulWidget {
  ServicesPage({Key? key}) : super(key: key);

  @override
  _ServicesPageState createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  int _counter=0;
  List<DataServices>? servicesList ;
  List<DataServices>? checkedList ;
  var hasNextPage = true;
  ScrollController? _controller;
  String nextPage= "";
  bool loadMore = true;
  String query = "";
  String _code = "";
  @override
  void initState() {
    // TODO: implement initState

    _counter = 0;
    checkedList = [];
   servicesList =  [];
    createUrl().then((url){
      setState(() {
        nextPage = url;
        print(url);
      });
      getServices();
    });

    _controller = ScrollController();

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
          backgroundColor: Color.fromRGBO(240,3,20 , 1.0),
          floatingActionButton: SizedBox(
            width: MediaQuery.of(context).size.width/1.1,
            height: MediaQuery.of(context).size.height/14,
            child: FloatingActionButton.extended(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0),),
              elevation: 2,
              onPressed: () {
                 if(checkedList!.length == 0){

                 }else{
                   Navigator.push(
                     context,
                     MaterialPageRoute(
                       builder: (context) =>
                           ChooseServicesProviderFromMap(type: "services" , lat: 30.014494, long: 31.2051646, items: checkedList,),
                     ),
                   );

                 }
              },
              label: Container(
                width: MediaQuery.of(context).size.width/1.1,
                height: MediaQuery.of(context).size.height/14,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  gradient: new LinearGradient(colors: [  Color.fromRGBO(240,3,20 , 0.5),  Colors.redAccent[200]!],
                      begin: const FractionalOffset(0.5, 0.0),
                      end: const FractionalOffset(0.0, 0.9),
                      stops: [0.0,1.0],
                      tileMode: TileMode.clamp
                  ),
                ),
                child: Stack(
                  children: <Widget>[
                    Center(child: Text(checkedList!.length == 0 ? "${tr('no_items_select')}": "${tr('confirm')}" ,  textAlign: TextAlign.center,style: TextStyle(color: Colors.white , fontSize: 20 ,  fontWeight: FontWeight.bold))),
                    Align(
                      alignment: Alignment(Localizations.localeOf(context).languageCode == "ar"  ? 0.9 : -0.9 , 0),

                      child:  Container(
                        padding: EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.fromRGBO(255, 117, 117 , 1.0)
                        ),
                        child: Text("$_counter" , style: TextStyle(color: Colors.white),),
                      )


                    )
                  ],
                ),
              ),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          appBar: AppBar( elevation: 0, centerTitle: true,title: Text(tr('lab_analysis')) , backgroundColor:  Color.fromRGBO(240,3,20 , 1.0),),
          body: Container(

            decoration: BoxDecoration(
              color: Color.fromRGBO(245, 245, 245 , 1.0),
              borderRadius: BorderRadius.only(topRight: Radius.circular(25) , topLeft: Radius.circular(25)),
            ),


            child:
            Container(
                    padding: EdgeInsets.only(left: 20, right: 20),
                    child: EasyListView(
                      physics: BouncingScrollPhysics(),
                      controller: _controller,
                      headerBuilder: headerBuilder,
                      itemCount: servicesList!.length,
                      scrollbarEnable: false,
                      itemBuilder: (context, index) =>servicesList!.length == 0 ?
                   Text(tr('no_data'))
                          :  Container(
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        serviceWidget(context , servicesList , index , (){
                            setState(() {
                              servicesList![index].add =  !servicesList![index].add;
                              if( servicesList![index].add){
                                checkedList!.add(servicesList![index]);
                                _counter ++;
                              }else{
                                checkedList!.removeWhere((e)=> e == servicesList![index]);
                                _counter --;
                              }

                            });
                          })
                      ],
                    ),

                ),
                      loadMore: loadMore,
                      onLoadMore: getServices,
                    ),

                ),




            ),
    );
  }

//  Widget categoryCard(String id , String image , String categoryName , String itemCount , String price , bool checked){
//    return
//  }


  Widget headerBuilder   (context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(height: 25),

        Card(
          margin: EdgeInsets.only(left: 20 , right: 20),
          elevation: 0,
          color: Colors.white,
          shape: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.3) , width: 1 ,) , borderRadius: BorderRadius.circular(50)),
          child: Container(
            child: Row(
              children: <Widget>[
                Expanded(child: codeCard() , flex: 4,),
                Expanded(child: goButton() , flex: 1,),
              ],
            ),
          ),
        ),

//        Row(
//          children: <Widget>[
//            Expanded(
//              flex: 6,
//              child: Container(
//                child: Card(
//                  elevation: 0.5,
//                  color: Colors.white,
//                //  margin: EdgeInsets.only(left: 20, right: 20),
//                  shape: RoundedRectangleBorder(
//                    borderRadius: BorderRadius.circular(25.0),
//                  ),
//                  child: TextField(
//                    enabled: true,
//                    cursorColor: Colors.red,
//
//                    onChanged: (val) {
//
//                      Timer(Duration(seconds: 3), (){
//                        setState(() {
//                          if(val.length == 0){
//                            query = "";
//                            servicesList.clear();
//                            createUrl().then((url){
//                              setState(() {
//                                nextPage = url;
//                                print(url);
//                              });
//                              getServices();
//                            });
//
//                          }else{
//                            query = "&query=$val";
//                            servicesList.clear();
//                            createUrl().then((url){
//                              setState(() {
//                                nextPage = url;
//                                print(url);
//                              });
//                              getServices();
//                            });
//
//                          }
//                        });
//                      });
//
//                    },
//                    maxLength: 250,
//                    decoration: InputDecoration(
//                      border: InputBorder.none,
//                      contentPadding: EdgeInsets.only(left: 10 , right: 10 , top: 10 ,bottom: 10),
//                      hintText: AppLocalizations.of(context).tr('search_by_service_name'),
//                      counterText: "",
//                      //prefixIcon: Icon(Icons.search),
//                    ),
//                  ),
//                ),
//              ),
//            ),
//
//            Expanded(
//              flex: 1,
//              child:ClipOval(
//                child: Material(
//                  color: Colors.red, // button color
//                  child: InkWell(
//                    child: SizedBox(width: 50, height: 50, child: Icon(Icons.search)),
//                    onTap: () {},
//                  ),
//                ),
//              )
//            )
//          ],
//        ),
        SizedBox(height: 10,)
      ],
    );
  }
  Future getServices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    getAllServices(context , nextPage).then((response){
      setState(() {
        servicesList!.addAll(response.services!.data!);
        nextPage = "${response.services!.nextPageUrl}&api_token=${prefs.get("api_token")}&per_page=10$query&category_id=9" ;
        loadMore = response.services!.nextPageUrl ==  null  ? false : true;
        if(servicesList!.length == 0 ){
         // whichState =  AppLocalizations.of(context).tr('no_data');
        }else{
        }
      });
    });
  }


  Future createUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var url = '${END_POINT_API}/claims/getAllServicesList?api_token=${prefs.get("api_token")}&per_page=10$query&category_id=9';
    return url;
  }


  //@Todo Create Textfield of card widget
  Widget codeCard(){
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(width: 10,),
          Expanded(child:
          TextField(
            onChanged: (val) {
              _code= val;

            },
            style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold ),
            textAlign: TextAlign.center,
            maxLines: 1,
            cursorColor: Colors.red,
            decoration: InputDecoration(
                border: InputBorder.none,
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
                hintText: tr('search_by_service_name'),
                counterText: ""
            ),
          ),

          ),

        ],
      ),
    );
  }

  //@Todo create go Button and check the internet and validations when clicked
  Widget goButton(){
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child:Center(
        child:Container(
          height:  55,
          width: MediaQuery.of(context).size.width/3 ,
          decoration: BoxDecoration(borderRadius: BorderRadiusDirectional.only(topEnd: Radius.circular(50) , bottomEnd: Radius.circular(50)), color: Colors.red,
//              boxShadow: [BoxShadow(
//                color: Colors.redAccent.withOpacity(0.1),
//                blurRadius: 10.0,
//                spreadRadius: 5.0,
//              ),]
          ),
          child:Center( child: Icon(Icons.search , color: Colors.white,) ),
        ) ,
      ),
      onTap: () async{
        FocusScope.of(context).requestFocus(new FocusNode());

        if(_code.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'write_something_to_search'}")));

        }
        else{
          query = "&query=$_code";
          servicesList!.clear();
          createUrl().then((url){
            setState(() {
              nextPage = url;
              print(url);
            });
            getServices();
          });
        }
      },
      borderRadius: BorderRadius.circular(50),
    ) ;
  }
}
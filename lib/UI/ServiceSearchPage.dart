import 'dart:async';

import 'package:directapp/Model/AvailableProvidersModel.dart';
import 'package:directapp/Model/SearchForServiceModel.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class ServiceSearchPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ServiceSearchPageState();
}

class _ServiceSearchPageState extends State<ServiceSearchPage> {
  var _service = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {

  return WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
            appBar: AppBar(centerTitle: true,title: Text(tr('request_save')), backgroundColor:  Color.fromRGBO(240,3,20 , 1.0),),
            backgroundColor: Colors.white,
            body:  SingleChildScrollView(
                child: Container(
                  margin: EdgeInsets.only(left: 30 , right: 30),
                  color: Colors.white,
                  child: Column(
                    children: <Widget>[
                      autoCompleteServiceSearch(),
                      SizedBox(height: 10,),
                      serviceProviderCard(),
                      SizedBox(height: 10,),
                      detailsCard(),
                    ],
                  ),
                )
            )
        ),

    );
  }


  Widget autoCompleteServiceSearch(){
    var searchForServiceModel= Provider.of<SearchForServiceModel>(context);
    var availableProvidersModel= Provider.of<AvailableProvidersModel>(context);
    return Container(
        color: Colors.white,
        margin: EdgeInsets.only(left: 2 , right: 2),
        child: Column(
          children: <Widget>[
            SizedBox(height: 20,),
            TextField(
              controller: _service,
              style: TextStyle(fontSize: 15 ),
              maxLines: 1,
              showCursor: searchForServiceModel.getClicked() ,
              cursorColor: Colors.black,
              decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder( borderSide: BorderSide(color: Colors.grey.withOpacity(0.3) , width: 1)),
                  focusedBorder: OutlineInputBorder( borderSide: BorderSide(color: Colors.grey.withOpacity(0.3) , width: 1)),
                  hintText: tr('search_for_service') ,
                  counterText: '',
                  contentPadding: EdgeInsets.only(top: 14 , bottom: 14 , right: 20 , left: 20)
              ),
              onTap: (){
                searchForServiceModel.changeStateClicked(true);
                availableProvidersModel.deleteAvailableProvidersList();
                searchForServiceModel.changeStateId("");
                searchForServiceModel.changeStateType("");
                searchForServiceModel.changeStateNoData(false);
                searchForServiceModel.changeStateQuery("");
                searchForServiceModel.changeStateLoading(false);
                searchForServiceModel.deleteSearchLis();
                availableProvidersModel.changeStateName("");
                availableProvidersModel.changeStateSave(0);
                availableProvidersModel.changeNetIncome(0);
                availableProvidersModel.changeStateGross(0);
                _service.text = "";
              },
              onChanged: (val){
                if(val.isEmpty){
                  searchForServiceModel.changeStateId("");
                  searchForServiceModel.changeStateType("");
                  searchForServiceModel.changeStateClicked(false);
                  searchForServiceModel.changeStateNoData(false);
                  searchForServiceModel.changeStateQuery("");
                  searchForServiceModel.changeStateLoading(false);
                  searchForServiceModel.deleteSearchLis();
                  availableProvidersModel.changeStateName("");
                  availableProvidersModel.changeStateSave(0);
                  availableProvidersModel.changeNetIncome(0);
                  availableProvidersModel.changeStateGross(0);
                }else{
                  Timer(Duration(seconds: 1), () {
                    searchForServiceModel.changeStateQuery(val);
                    searchForServiceModel.deleteSearchLis();
                    searchForServiceModel.changeStateLoading(true);
                    getSearchForService(context , searchForServiceModel.getQuery().toString()).then((response){
                      if(response.results!.length == 0 ){
                        searchForServiceModel.changeStateNoData(true);
                      }else{
                        searchForServiceModel.deleteSearchLis();
                        searchForServiceModel.changeStateSearchLis(response.results!);
                        searchForServiceModel.changeStateNoData(false);
                      }
                      searchForServiceModel.changeStateLoading(false);
                    });
                  });

                }

              },
            ),
            searchForServiceModel.getQuery().toString().isEmpty || searchForServiceModel.getNoData()  ? Container(): Container(
              decoration: BoxDecoration( border: Border.all(color: Colors.grey.withOpacity(0.3) , width: 1) ),
              child: Container(
                height: 120,
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ListView.builder(
                        physics: BouncingScrollPhysics(),
                        itemCount: searchForServiceModel.getSearchList().length,
                        shrinkWrap: true,
                        itemBuilder: (context , index){
                          return Column(
                            children: <Widget>[
                              ListTile(
                                title: Text(searchForServiceModel.getSearchList()[index].name),
                                dense: true,
                                onTap: (){
                                  searchForServiceModel.changeStateQuery("");
                                  searchForServiceModel.changeStateType(searchForServiceModel.getSearchList()[index].type.toString());
                                  searchForServiceModel.changeStateId(searchForServiceModel.getSearchList()[index].id.toString());
                                  getAvailableServiceProvider(
                                      context, searchForServiceModel.getId().toString(),
                                      searchForServiceModel.getType().toString()).then((response){
                                    availableProvidersModel.changeStateAvailableProvidersList(response.result!);
                                  });

                                  print( searchForServiceModel.getSearchList()[index].id);
                                  _service.text = searchForServiceModel.getSearchList()[index].name;
                                  searchForServiceModel.changeStateClicked(false);
                                },
                              ),
                              Divider(height: 1, color: Colors.grey.withOpacity(0.5),)

                            ],

                          );
                        } ,),

                      searchForServiceModel.getLoading() == false ? Container() :
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          SizedBox(height: 10,),
                          CircularProgressIndicator(),
                        ],
                      ),

                    ],

                  ),
                ),
              ),
            ),
            SizedBox(height: 10,)
          ],
        )
    );
  }

  Widget detailsCard(){
    var availableProvidersModel= Provider.of<AvailableProvidersModel>(context);
    if(availableProvidersModel.getNetIncome()==0){
      return Container();
    }else{
      return Card(
        child: Column(
          children: <Widget>[
            ListTile(
              title: Text( tr('gross_price') ,),
              trailing: Text(availableProvidersModel.getGross().toString()),
            ),
            Divider(height: 1, color: Colors.grey.withOpacity(0.6),),
            ListTile(
              title: Text(tr('net_price') ,),
              trailing: Text(availableProvidersModel.getNetIncome().toString()),
            ),
            Divider(height: 1, color: Colors.grey.withOpacity(0.6),),
            ListTile(
              title: Text(tr('you_save') ,),
              trailing: Text(availableProvidersModel.getSave().toString()),
            ),
            Divider(height: 1, color: Colors.grey.withOpacity(0.6),)
          ],
        ),
      );
    }


  }


  Widget serviceProviderCard() {
    var searchForServiceModel= Provider.of<SearchForServiceModel>(context);
    var availableProvidersModel= Provider.of<AvailableProvidersModel>(context);
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: OutlineInputBorder(borderSide: BorderSide(
        color: Colors.grey.withOpacity(0.1), width: 1,),
          borderRadius: BorderRadius.circular(5)),
      child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () {
            if(searchForServiceModel.getId().toString().isEmpty){
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr("pick_service")}")));
            }else {
              showDialog(
                  context: context,
                  builder: (BuildContext context) =>
                      Padding(
                          padding: EdgeInsets.all(50),
                          child: Material(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white,
                            child: Container(
                                height: 100,
                                padding: EdgeInsets.all(20),
                                child:

                                availableProvidersModel.getAvailableProvidersList().length != 0 ?
                                new ListView.builder(
                                    addAutomaticKeepAlives: true,
                                    shrinkWrap: true,
                                    physics: ClampingScrollPhysics(),
                                    itemCount: availableProvidersModel.getAvailableProvidersList().length,
                                    itemBuilder: (BuildContext buildContext,
                                        int index) =>
                                    new Container(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment
                                            .center,
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: <Widget>[
                                          ListTile(
                                            onTap: () {
                                              Navigator.pop(context);
                                              availableProvidersModel
                                                  .changeNetIncome(
                                                  availableProvidersModel.getAvailableProvidersList()[index].netPrice);
                                              availableProvidersModel
                                                  .changeStateGross(
                                                  availableProvidersModel.getAvailableProvidersList()[index]
                                                      .growthPrice);
                                              availableProvidersModel
                                                  .changeStateSave(
                                                  availableProvidersModel.getAvailableProvidersList()[index]
                                                      .growthPrice -
                                                      availableProvidersModel.getAvailableProvidersList()[index]
                                                          .netPrice);
                                              availableProvidersModel
                                                  .changeStateName(
                                                  availableProvidersModel.getAvailableProvidersList()[index]
                                                      .name);

                                            },
                                            contentPadding: EdgeInsets.all(0.0),
                                            title: Text(
                                              availableProvidersModel.getAvailableProvidersList()[index].name,
                                            ),
//                                                      leading: Container(
//                                                          width: 24,
//                                                          height: 24,
//
//
//
//                                                          child: FadeInImage.assetNetwork(placeholder: 'logo.png', image: searchForServiceModel.getSearchList()[index].icon ,  fit: BoxFit.cover,)
//                                                      ),
                                          ),
                                          Divider(
                                            color: Colors.grey.withOpacity(0.5),
                                            height: 2,)
                                        ],
                                      ),

                                    )) :

                                // By default, show a loading spinner.
                                Center(child: CircularProgressIndicator())



                            ),
                          )
                      )
              );
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(width: 15,),

              Expanded(child:
              Text(availableProvidersModel.getName().toString().isEmpty ? tr('choose_service_provider') : availableProvidersModel.getName(), style: TextStyle(
                fontSize: 15,
                color: Colors.black,),),
                flex: 5,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.expand_less, color: Colors.grey.withOpacity(0.6),),
                    Icon(
                      Icons.expand_more, color: Colors.grey.withOpacity(0.6),),
                  ],
                ),

                flex: 1,

              ),
              SizedBox(width: 10, height: 55,),

            ],
          )
      ),
    );
  }


  Future<bool>  _onWillPop() {
    var searchForServiceModel= Provider.of<SearchForServiceModel>(context);
    var availableProvidersModel= Provider.of<AvailableProvidersModel>(context);
    searchForServiceModel.changeStateId("");
    searchForServiceModel.changeStateType("");
    searchForServiceModel.changeStateClicked(false);
    searchForServiceModel.changeStateNoData(false);
    searchForServiceModel.changeStateQuery("");
    searchForServiceModel.changeStateLoading(false);
    searchForServiceModel.deleteSearchLis();
    availableProvidersModel.changeStateName("");
    availableProvidersModel.changeStateSave(0.0);
    availableProvidersModel.changeNetIncome(0.0);
    availableProvidersModel.changeStateGross(0.0);
    Navigator.pop(context);
    return Future.value(true);
  }

}

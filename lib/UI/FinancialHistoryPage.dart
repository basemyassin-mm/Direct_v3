
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/FinancialModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class FinancialHistoryPage extends StatefulWidget {
  FinancialHistoryPage({Key? key, this.title}) : super(key: key);

  final String? title;


  @override
  _FinancialHistoryPageState createState() => _FinancialHistoryPageState();
}

class _FinancialHistoryPageState extends State<FinancialHistoryPage> {
  late Future<FinancialModelAPI?> userTransactions;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    userTransactions = fetchTransactions(context);


  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
              appBar: AppBar(centerTitle: true,title: Text(tr('financial_history')), backgroundColor:  Color.fromRGBO(240,3,20 , 1.0),),
              body:Container(
                child:
                FutureBuilder<FinancialModelAPI?>(
                  future: userTransactions,
                  builder: (context, snapshot) {
                    if (snapshot.hasData){
                      if(snapshot.data!.transactions!.length == 0){
                        return Center(child: Text(tr('no_data')),);
                      }else {
                        return ListView.builder(
                          physics: ClampingScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: snapshot.data!.transactions!.length,
                          itemBuilder: (context, index) {
                            return Container(child: approvedCard(
                                "# ${snapshot.data!.transactions![index].id}",
                                snapshot.data!.transactions![index].amount,
                                snapshot.data!.transactions![index].amount < 0
                                    ? tr('withdrawal')
                                    : tr('deposit'),
                                snapshot.data!.transactions![index].createdAt
                            ) ,
                            margin: EdgeInsets.only(top: 10),
                            );
                          },
                        );
                      }
                    } else if (snapshot.hasError) {
                      return Center(child: Text(tr('no_internet')));
                    }
                    // By default, show a loading spinner.
                    return Center(child: CircularProgressIndicator());
                  },
                )
              ),
      );
  }



  //Todo Create Approved Card
  Widget approvedCard( _id ,  _price ,  _type ,  _date){
    return InkWell(
      key: Key(_id),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: (){

      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child:Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(DateTime.parse(_date).day.toString(), textAlign: TextAlign.center, style: TextStyle(fontSize: 20 , fontWeight: FontWeight.bold ), ),
                Text(generateMonthNameFromDateNumber(DateTime.parse(_date).month) , textAlign: TextAlign.center,  style: TextStyle(fontSize: 17 , height: 0.5),),
                SizedBox(height: 2, child: Container(color: Colors.grey.withOpacity(0.2), width: 30 , height: 0.5),),
                Text("${DateTime.parse(_date).year.toString()}" , textAlign: TextAlign.center,  style: TextStyle(fontSize: 11), ),
              ],
            ),
            flex: 1,
          ),
          Expanded(
            flex: 8,
            child: Card(
              child: Container(
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      child: Transform.rotate(
                        child: Icon(Icons.monetization_on, color: Colors.grey.withOpacity(0.05), size: 200,),
                        angle: 12,
                      ),
                      right: -60,
                      top: -20,
                    ),

                    Positioned(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text("$_price EGP" , textAlign: TextAlign.end, style: TextStyle(fontSize: 16 , fontWeight: FontWeight.bold , color: Colors.black),  ),
                          Text("$_id" , textAlign: TextAlign.end, style: TextStyle(fontSize: 14 , fontWeight: FontWeight.bold , color: Colors.red),  ),

                        ],
                      ),
                      right: 15,
                      left: 15,
                      top: 20,
                    ),
                    Container(
                        padding: EdgeInsets.only(left: 15 , top: 10 , bottom: 10 , right: 15 ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Padding(
                              child: Text("$_type" , style: TextStyle(fontWeight: FontWeight.bold , fontSize: 18 )),
                              padding: EdgeInsets.only(left: 2),
                            ),
                            Text("${DateTime.parse(_date).hour}:${DateTime.parse(_date).minute}:${DateTime.parse(_date).second}" , style: TextStyle( fontSize: 14 , color: Colors.grey), ),
                          ],
                        )
                    ),
                  ],
                ),
              ),
            ),
          )

        ],
      ),
    );
  }
}
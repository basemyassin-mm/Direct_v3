import 'dart:async';
import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/nonDispensedClaimsModelAPI.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class PatientPendingApprovedPage extends StatefulWidget {
  final String? title;

  const PatientPendingApprovedPage({Key? key, this.title}) : super(key: key);

  @override
  _PatientPendingApprovedPageState createState() =>
      _PatientPendingApprovedPageState();
}

class _PatientPendingApprovedPageState
    extends State<PatientPendingApprovedPage> {
  Timer? _timer;
  String? doctorName;
  late Future<NonDispensedClaimsModelAPI> userClaims;
  final TextEditingController _providerNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    userClaims = nonDispensedClaims(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _providerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(tr('prescriptions')),
        backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.popAndPushNamed(context, "/UploadeImagesScreen");
        },
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: const Color.fromRGBO(245, 245, 245, 1.0),
          borderRadius: const BorderRadius.only(
              topRight: Radius.circular(25), topLeft: Radius.circular(25)),
        ),
        child: Container(
          height: MediaQuery.of(context).size.height,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FutureBuilder<NonDispensedClaimsModelAPI>(
          future: userClaims,
          builder: (context, snapshot) {
            if (snapshot.hasData){
              if(snapshot.data!.claims!.length == 0){
                return Center(child: Text(tr('no_data')),);
              }else {
                return ListView.builder(
                    addAutomaticKeepAlives: true,
                    shrinkWrap: true,
                    physics: BouncingScrollPhysics(),
                    itemCount: snapshot.data!.claims!.length,
                    itemBuilder: (BuildContext buildContext, int index){

                      if(snapshot.data!.claims![index].status!.contains("approved")) {
                        return approvedCard(
                          snapshot.data!.claims![index].id.toString(),
                          snapshot.data!.claims![index].doctorName == null ? "Untitled": snapshot.data!.claims![index].doctorName!,
                          snapshot.data!.claims![index].itemsCount.toString(),
                          snapshot.data!.claims![index].statusTranslate!,
                          DateTime.parse(snapshot.data!.claims![index].createdAt!),
                          generateMonthNameFromDateNumber(DateTime.parse(snapshot.data!.claims![index].createdAt!).month) ,

                        );


                      }else {

                        return pendingCard(
                            snapshot.data!.claims![index].id.toString(),
                            snapshot.data!.claims![index].doctorName == null ? "Untitled": snapshot.data!.claims![index].doctorName!,
                            snapshot.data!.claims![index].itemsCount.toString(),
                            snapshot.data!.claims![index].statusTranslate!,
                            snapshot.data!.claims![index].createdAt!,
                            snapshot,
                            index
                        );

                      }
                    }
                );
              }
            } else if (snapshot.hasError) {
              print(snapshot.error);
              return Center(child: Text(tr('no_internet')));
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
        ),
      ),
    );
  }

  // Approved Card widget

  Widget approvedCard(String id , String doctorName , String itemCount , String status , DateTime date , String month){
    return InkWell(
      key: Key(id),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CategoriesPage(doctorName: doctorName, id:id),
          ),
        );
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
                Text("${date.day}" , textAlign: TextAlign.center, style: TextStyle(fontSize: 20 , fontWeight: FontWeight.bold ), ),
                Text("$month" , textAlign: TextAlign.center,  style: TextStyle(fontSize: 17 , height: 0.5 ),),
                SizedBox(height: 2, child: Container(color: Colors.grey.withOpacity(0.2), width: 30 , height: 0.5),),
                Text("${date.year}" , textAlign: TextAlign.center,  style: TextStyle(fontSize: 11 ), ),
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
                        child: Icon(Icons.assignment, color: Colors.grey.withOpacity(0.1), size: 200,),
                        angle: 12,
                      ),
                      right: -60,
                      top: -20,
                    ),
                    Positioned(
                      child: Text("$status" , textAlign: TextAlign.end, style: TextStyle(fontSize: 18 , fontWeight: FontWeight.bold , color: Color.fromRGBO(0, 217, 171, 1.0)),  ),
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
                              child: Text("$doctorName" , style: TextStyle(fontWeight: FontWeight.bold , fontSize: 18 )),
                              padding: EdgeInsets.only(left: 2 , right: 2),
                            ),
                            Text("$itemCount ${tr('items') }" , style: TextStyle( fontSize: 14 , color: Colors.grey), ),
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


  String changeTimerDate(String date) {
    String dateBetween =
        "${(DateTime.now().difference(DateTime.parse(date))).toString()} ";
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        setState(() {
          dateBetween =
              "${(DateTime.now().difference(DateTime.parse(date))).toString()}";
        });
      }
    });
    return dateBetween;
  }

  Widget pendingCard(String id, String doctorName, String itemCount,
      String status, String date, AsyncSnapshot snapshot, int index) {
    List<String> dateTimer = changeTimerDate(date).split(":");
    return Row(
      key: Key(id),
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(DateTime.parse(date).day.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(generateMonthNameFromDateNumber(DateTime.parse(date).month)
                  .toString()),
              const SizedBox(
                height: 2,
                child: Divider(thickness: 0.5, color: Colors.grey),
              ),
              Text("${DateTime.parse(date).year}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
        Expanded(
          flex: 8,
          child: Card(
            child: Stack(
              children: <Widget>[
                Positioned(
                  right: -60,
                  top: -20,
                  child: Transform.rotate(
                    angle: 12,
                    child: Icon(
                      Icons.assignment,
                      color: Colors.grey.withOpacity(0.1),
                      size: 200,
                    ),
                  ),
                ),
                Positioned(
                  right: 15,
                  left: 15,
                  top: 15,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text("$status",
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(dateTimer[0],
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const Text("h",
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(dateTimer[1],
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const Text("m",
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(left: 15 , top: 10 , bottom: 10 , right: 15 ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      InkWell(
                        highlightColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              child: Text("$doctorName" , style: TextStyle(fontWeight: FontWeight.bold , fontSize: 18 )),
                              padding: EdgeInsets.only(left: 2),
                            ),
                            Icon(Icons.edit  , size: 15,)
                          ],
                        ),
                        onTap: (){
                          _providerNameController.text = doctorName == "Untitled" ? "" : doctorName;
                          BottomSheet(
                             // Also default
                              builder: (context) => changeDoctorName(id , snapshot , index), onClosing: () {  },
                          );
                        },
                      ),
                      Text("${ status }" , style: TextStyle( fontSize: 14 , color: Colors.grey), ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  Widget changeDoctorName(String claimId , snapshot , index){
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: EdgeInsets.only(left: 20 , right: 20 ,top: 20 , bottom: 20),
          child: Card(
            margin: EdgeInsets.all(0.0),
            elevation: 0,
            color: Colors.white,
            shape: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.2) , width: 1 ,) , borderRadius: BorderRadius.circular(10)),
            child:
            TextFormField(
              controller: _providerNameController,
              onChanged: (val) {
                doctorName = val;
              },
              style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold),
              maxLines: 1,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(left: 20 ,  top: 20 , bottom: 20 , right: 20),
                  hintText: tr('write_doctor_name')
              ),
            ),
          ),
        ),

        Container(
          padding: EdgeInsets.only(bottom: 20),
          child: InkWell(
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width/2,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(tr('send') , style: TextStyle(color: Colors.white ,fontWeight: FontWeight.bold , fontSize: 15),),
              ),
            ),
            onTap: () async {
              Navigator.pop(context);
              updateClaimDoctorName(context , doctorName! , claimId).then((response){
                setState(() {
                  snapshot.data.claims[index].doctorName = doctorName;
                });
              });
            },
          ),
        )
      ],
    );
  }

}

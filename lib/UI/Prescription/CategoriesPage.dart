import 'package:directapp/UI/Prescription/CategoryDrugsEditingPage.dart';
import 'package:directapp/UI/Prescription/CategoryServiceEditingPage.dart';
import 'package:directapp/UI/Prescription/ItemsCheckoutPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';




class CategoriesPage extends StatefulWidget {
  CategoriesPage({Key? key, this.doctorName , this.id }) : super(key: key);
  final String? doctorName;
  final String? id;

  @override
  _CategoriesPageState createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  dynamic payAmount = 0.0 ;
  dynamic grossPrice = 0.0;

 late Future<CategoryModelAPI> categoriesList;
  late List<Items> items;
  List ?type ;
  List ?category_id ;
  List ?provider_id ;
  Future<SharedPreferences> getSharedPref() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs;
  }
  @override
  void initState() {
    // TODO: implement initState
    items = [];
    getSharedPref().then((prefs){
      setState(() {
        type = prefs.getStringList("type");
        category_id = prefs.getStringList("category_id");
        provider_id = prefs.getStringList("provider_id");
      });

    });
    fetchCategories(context , widget.id!).then((category){

      for(int i =0; i < category.claimCategories!.length; i++){
        setState(() {
          payAmount +=   category.claimCategories![i].totalFinalNetPrice;
          grossPrice += category.claimCategories![i].totalGrossPrice ;
        });
            items.addAll(category.claimCategories![i].items!);

      }
    });


    categoriesList = fetchCategories(context , widget.id!);


    super.initState();
  }
  @override
  Widget build(BuildContext context) {

    return
        WillPopScope(
          onWillPop: _onWillPop,
          child: Scaffold(
            backgroundColor: Color.fromRGBO(240,3,20 , 1.0),
            floatingActionButton: SizedBox(
              width: MediaQuery.of(context).size.width/1.1,
              height: MediaQuery.of(context).size.height/14,
              child: FloatingActionButton.extended(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0),),
                elevation: 2,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ItemsCheckoutPage(items:items , payAmount: payAmount.toString() , grossPrice: grossPrice.toString() ),
                    ),
                  );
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
                    Center(child: Text("${tr('pay_all')}" ,  textAlign: TextAlign.center,style: TextStyle(color: Colors.white , fontSize: 20 ,  fontWeight: FontWeight.bold))),
                        Positioned(
                          right: 20,
                          top: 15,
                          child: RichText(
                              text: TextSpan(text: "${int.parse(payAmount.toString().split(".")[0]) >= 0 ? int.parse(payAmount.toString().split(".")[0] ): "0"}", style: TextStyle(color: Colors.white , fontSize: 16 , fontWeight: FontWeight.bold ),
                                  children: [
                                    TextSpan(text: " EGP"  , style: TextStyle(color: Color.fromRGBO(240, 240, 240, 1.0) , fontSize: 12  ),)
                                  ]
                              ),
                          ),
                        )
                    ],
                  ),
                ),
              ),
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
            appBar: AppBar( elevation: 0, centerTitle: true,title: Text(widget.doctorName!) , backgroundColor:  Color.fromRGBO(240,3,20 , 1.0),),
            body: Container(
              decoration: BoxDecoration(
                color: Color.fromRGBO(245, 245, 245 , 1.0),
                borderRadius: BorderRadius.only(topRight: Radius.circular(25) , topLeft: Radius.circular(25)),
              ),

                child: FutureBuilder<CategoryModelAPI>(
                  future: categoriesList,
                  builder: (context, snapshot) {

                    if (snapshot.hasData){
                      if(snapshot.data!.claimCategories!.isEmpty){
                        return Center(child: Text(tr('no_data')),);
                      }else {

                           return   Container(
                             height: MediaQuery.of(context).size.height,
                             padding: EdgeInsets.only(left: 10 , right: 10 , top: 5 ),
                             child: GridView.builder(
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2 , mainAxisSpacing: 10 ),
                                    addAutomaticKeepAlives: true,
                                    shrinkWrap: true,
                                    physics: BouncingScrollPhysics(),
                                    itemCount: snapshot.data!.claimCategories!.length,
                                    itemBuilder: (BuildContext buildContext, int index){

                                      return
                                        Container(
                                          child: InkWell(
                                            onTap: (){
                                              if(snapshot.data!.claimCategories![index].type == "services"){
                                                Navigator.pop(context);
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        CategoryServiceEditingPage(
                                                            type:snapshot.data!.claimCategories![index].type! ,
                                                            items: snapshot.data!.claimCategories![index].items! ,
                                                            claimId: widget.id.toString() ,
                                                            categoryId:snapshot.data!.claimCategories![index].category!.id.toString(),
                                                            providerId:snapshot.data!.claimCategories![index].provider!.id.toString() ,
                                                            doctorName:widget.doctorName! ,
                                                          title: (snapshot.data!.claimCategories![index].category?.name?.en == "Imported" ||
                                                              snapshot.data!.claimCategories![index].category?.name?.en == "Local")
                                                              ? "drugs"
                                                              : (Localizations.localeOf(context).languageCode == "ar"
                                                              ? snapshot.data!.claimCategories![index].category?.name?.ar ?? "Default AR Title" // Provide a default value if null
                                                              : snapshot.data!.claimCategories![index].category?.name?.en ?? "Default EN Title"), // Provide a default value if null
                                                        ),
                                                  ),
                                                );
                                              }else{
                                                Navigator.pop(context);
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        CategoryDrugsEditingPage(type:snapshot.data!.claimCategories![index].type! ,
                                                            items: snapshot.data!.claimCategories![index].items! ,
                                                            claimId: widget.id.toString() ,
                                                            categoryId:snapshot.data!.claimCategories![index].category!.id.toString() ,
                                                            providerId:snapshot.data!.claimCategories![index].provider!.id.toString() ,
                                                            doctorName:widget.doctorName! ,
                                                          title: (snapshot.data!.claimCategories![index].category?.name?.en == "Imported" ||
                                                              snapshot.data!.claimCategories![index].category?.name?.en == "Local")
                                                              ? "drugs"
                                                              : (Localizations.localeOf(context).languageCode == "ar"
                                                              ? snapshot.data!.claimCategories![index].category?.name?.ar ?? "Default AR Title" // Provide a default value if null
                                                              : snapshot.data!.claimCategories![index].category?.name?.en ?? "Default EN Title"), // Provide a default value if null
                                                        ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: Card(
                                              key: Key(index.toString()),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0),),
                                              child: Stack(
                                                children: <Widget>[
                                                  Positioned(
                                                    left: 10,
                                                    top: 7,
                                                    child:
                                                    Container(
                                                      decoration: BoxDecoration(color: Color.fromRGBO(240,3,20 ,0.1) , shape: BoxShape.circle , border: Border.all(color: Color.fromRGBO(240,3,20 , 0.8)) ),
                                                      width: 30,
                                                      height: 30,
                                                      // child: CircularCheckBox(
                                                      //     inactiveColor: Colors.transparent,
                                                      //     value:  snapshot.data.claimCategories[index].check ,
                                                      //     materialTapTargetSize: MaterialTapTargetSize.padded,
                                                      //     onChanged: (bool value) {
                                                      //       setState(() {
                                                      //         snapshot.data.claimCategories[index].check = value;
                                                      //        if( snapshot.data.claimCategories[index].check == true ){
                                                      //            payAmount = payAmount +  snapshot.data.claimCategories[index].totalFinalNetPrice;
                                                      //
                                                      //         }else{
                                                      //            payAmount = payAmount -  snapshot.data.claimCategories[index].totalFinalNetPrice;
                                                      //          }
                                                      //       });
                                                      //     }
                                                      // ),
                                                    ),
                                                  ),
                                                  Positioned(
                                                      right: 10,
                                                      top: 7,
                                                      child: Text("${ snapshot.data!.claimCategories![index].items!.length} ${tr('items') }" , style: TextStyle(color: Colors.grey , fontSize: 16 , fontWeight: FontWeight.bold),)
                                                  ),
                                                  Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: <Widget>[
                                                      SizedBox(height: 10,),
                                                      ClipRRect(
                                                        borderRadius: new BorderRadius.circular(100),
                                                        child:
                                                        new Container(
                                                            decoration: BoxDecoration( borderRadius:  BorderRadius.circular(100) , color: Colors.white),
                                                            height: 40,
                                                            width: 40,
                                                            child: FadeInImage.assetNetwork(
                                                              placeholder: 'assets/logo.png',
                                                              image:snapshot.data!.claimCategories![index].totalFinalNetPrice.toString(),
                                                              fit: BoxFit.cover,
                                                            )
                                                        ),
                                                      ),

                                                      Text("${ snapshot.data!.claimCategories![index].category!.name!.en == "Imported" || snapshot.data!.claimCategories![index].category!.name!.en == "Local"? "drugs" :Localizations.localeOf(context).languageCode == "ar" ? snapshot.data!.claimCategories![index].category!.name!.ar : snapshot.data!.claimCategories![index].category!.name!.en}" ,textAlign: TextAlign.center, style: TextStyle(color: Colors.black , fontSize: 18 ,  fontWeight: FontWeight.bold),),
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: <Widget>[
                                                          Text("${snapshot.data!.claimCategories![index].totalGrossPrice}" , style: TextStyle(color: Colors.grey , fontSize: 14 , fontWeight: FontWeight.bold ,decoration: TextDecoration.lineThrough , decorationColor: Color.fromRGBO(240,3,20 ,1.0) ,  ),),
                                                          RichText(
                                                            text: TextSpan(text: "  ${snapshot.data!.claimCategories![index].totalFinalNetPrice}"  , style: TextStyle(color: Colors.black , fontSize: 14 ,  fontWeight: FontWeight.bold),
                                                                children: [
                                                                  TextSpan(text: " EGP"  , style: TextStyle(color: Colors.grey , fontSize: 15 ,  fontWeight: FontWeight.bold),)
                                                                ]
                                                            ),
                                                          )
                                                        ],
                                                      ),

                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: <Widget>[
                                                          Text("${snapshot.data!.claimCategories![index].provider!.name!.en!.length <10 ? snapshot.data!.claimCategories![index].provider!.name!.en :snapshot.data!.claimCategories![index].provider!.name!.en!.substring(0,10)}", style: TextStyle(color: Colors.grey , fontSize: 12, fontWeight: FontWeight.bold  ),),
                                                          SizedBox(width: 5,),
                                                          Icon(Icons.mode_edit , color: Color.fromRGBO(240,3,20 ,1.0) , size: 13,),
                                                          Text(tr("change") , style: TextStyle(color: Color.fromRGBO(240,3,20 ,1.0) , fontSize: 12,   ),),
                                                        ],
                                                      ),

                                                    ],
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        );


                              }
                        ),
                           );
                      }
                    } else if (snapshot.hasError) {
                      print(snapshot.error);
                      return Center(child: Text(tr('no_internet')));
                    }
                    // By default, show a loading spinner.
                    return Center(child: CircularProgressIndicator());
                  },
                )

              ),

    ),
    );
  }


  Future<bool>  _onWillPop() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList("type", []);
    await prefs.setStringList("category_id", []);
    await prefs.setStringList("provider_id", []);
    Navigator.pop(context);
    return Future.value(true);
  }

}
import 'dart:async';
import 'package:directapp/Model/NotificationModel.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/NotificationsModel.dart';
import 'package:easy_listview_l7/easy_listview_l7.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:page_transition/page_transition.dart';

class NotificationPage extends StatefulWidget {
  NotificationPage({Key? key, this.id}) : super(key: key);
  final String? id;

  @override
  _NotificationPageState createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  var itemCount = 0;
  var hasNextPage = true;
  static List<DataOuter>? notificationList;
  ScrollController? _controller;
  String nextPage= "";
   bool loadMore = true;
   String? whichState;
  @override
  void initState() {
    notificationList = [];
    createUrl().then((url){
      setState(() {
        nextPage = url;
      });
      getNotifications();
    });
    _controller = ScrollController();
    // TODO: implement initState
    super.initState();
  }


  @override
  void dispose() {
    _controller!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    whichState = tr('loading');


   return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(centerTitle: true,
            title: Text(tr('notification')),
            backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
          ),
          body:
                  EasyListView(
                  physics: BouncingScrollPhysics(),
                  controller: _controller,
                  headerBuilder: headerBuilder,
                  itemCount: notificationList!.length,
                  scrollbarEnable: false,
                  itemBuilder: (context, index) => Container(
                    child: InkWell(
                      key: Key(notificationList![index].id!),
                      child: Container(
                        padding: EdgeInsets.only(right: 10 , left: 10) ,
                        child: Stack(
                          children: <Widget>[
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                SizedBox(height: 10,),
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Container(width: MediaQuery.of(context).size.width,child: Text(notificationList![index].data!.title! , style: TextStyle(fontSize: 16 , fontWeight: FontWeight.bold ,color: Colors.black ), textAlign: TextAlign.right,)),
                                ),
                                SizedBox(height: 2,),
                                Text(notificationList![index].data!.body! , style: TextStyle(fontSize: 16  ,color: Colors.grey), textAlign: TextAlign.right),
                                SizedBox(height: 2,),
                                Container( width: MediaQuery.of(context).size.width,child: Text(notificationList![index].createdAt! , style: TextStyle(fontSize: 15  ,color: Colors.grey), textAlign: TextAlign.right)),
                                SizedBox(height: 3,),
                                Divider(height: 1 , color: Colors.grey.withOpacity(0.5),)
                              ],
                            ),
                            Positioned(child: notificationList![index].readAt == null ? Icon(Icons.done , color:  Color.fromRGBO(240, 3, 20, 1.0).withOpacity(0.5)) : Icon(Icons.done_all , color:  Color.fromRGBO(240, 3, 20, 1.0),) , left: 10, top: 15,)
                          ],
                        ) ,
                      ),
                      onTap: (){
                        var notificationModel= Provider.of<NotificationModel>(context);
                        if(notificationList![index].readAt == null){
                          setState(() {
                            notificationList![index].readAt = "";
                          });
                          markAsRead(context , notificationList![index].id!).then((response){

                            if(notificationModel.getNotificationCount() == "0"){
                              notificationModel.changeStateShowBadge(false);
                            }else{
                              notificationModel.changeStateShowBadge(true);
                              notificationModel.changeStateNotificationCount( (int.parse(notificationModel.getNotificationCount())-1).toString() );
                            }

                          });
                        }
                      },
                    )
                  ),
                    loadMore: loadMore,
                    onLoadMore: getNotifications,
                    loadMoreWhenNoData: notificationList!.length == 0,
                    footerBuilder: fotter,

      ));
  }




  var headerBuilder = (context) =>
                  Align(
                    alignment: Alignment.topLeft,
                    child:
                      InkWell(
                        child: Container(
                          child: Container(
                            child:   Text(tr('read_all'), style: TextStyle(color: Colors.red , fontSize: 11), textAlign: TextAlign.center,),
                            padding: EdgeInsets.only(left: 10 , right: 10 , top: 10 ,bottom: 20),
                          ),
                        ),
                        onTap: (){
                          var notificationModel= Provider.of<NotificationModel>(context);
                          if(notificationModel.getNotificationCount() == "0"){

                          }else {
                            notificationModel.changeStateShowBadge(false);
                            notificationModel.changeStateNotificationCount("0");
                            markAllAsRead(context).then((response) {
                              Navigator.pushReplacement(context, PageTransition(type: PageTransitionType.fade, child: NotificationPage()));
                            });
                          }
                        },
                      )
                  );

  Widget fotter(context){
    return  Container(alignment: AlignmentDirectional.center,child: Center(child:  Text(tr('no_data')),));
  }





  Future getNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    getAllNotifications(context , nextPage).then((response){
      print("onLoadMoreEvent");
      setState(() {
        notificationList!.addAll(response.notifications!.data! );
        nextPage = "${response.notifications!.nextPageUrl}&api_token=${prefs.get("api_token")}&per_page=10" ;
        loadMore = response.notifications!.nextPageUrl ==  null  ? false : true;
        if(notificationList!.length == 0 ){
          whichState =  tr('no_data');
        }else{
        }
      });
    });
  }



  Future createUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var url = '${END_POINT_API}/notifications/getAll?api_token=${prefs.get("api_token")}&per_page=10';
    return url;
  }

}

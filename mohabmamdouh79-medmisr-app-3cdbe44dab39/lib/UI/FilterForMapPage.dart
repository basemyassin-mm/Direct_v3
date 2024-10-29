import 'dart:async';
import 'package:directapp/UI/MapPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

class FilterForMapPage extends StatefulWidget {
  FilterForMapPage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _FilterForMapPageState createState() => _FilterForMapPageState();
}

class _FilterForMapPageState extends State<FilterForMapPage> {
  String _filter_by_type = "";
  String _filter_by_type_id = "";
  int? _serviceId;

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
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              height: 100,
            ),
            Text(
              tr('search_providers_service_type'),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            SizedBox(
              height: 30,
            ),
            provider_Service_Category_Card(),
            SizedBox(
              height: 30,
            ),
            InkWell(
              child: Center(
                child: Container(
                    margin: EdgeInsets.only(right: 20, left: 20),
                    height: 50,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.0),
                        color: Color.fromRGBO(240, 3, 20, 1.0)),
                    child: Center(
                      child: Text(
                        tr('search'),
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    )),
              ),
              onTap: () {
                Navigator.push(
                    context,
                    PageTransition(
                        type: PageTransitionType.fade,
                        child: MapPage(serviceId: _filter_by_type_id)));

//                  Navigator.push(
//                    context,
//
//                    MaterialPageRoute(
//                      builder: (context) => MapPage(serviceId: _filter_by_type_id),
//                    ),
//                  );
              },
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
      // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  Widget provider_Service_Category_Card() {
    return Card(
      margin: EdgeInsets.only(left: 20, right: 20),
      elevation: 1,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10)),
      child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        onTap: () {
          showDialog(
            context: context,
            builder: (BuildContext context) => Padding(
              padding: EdgeInsets.all(50),
              child: Material(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
                child: Container(
                  padding: EdgeInsets.all(20),
                  child: FutureBuilder<ProviderCategoriesModelAPI?>(
                    future: fetchProvidersCategory(context),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text(tr('no_internet')));
                      } else if (!snapshot.hasData || snapshot.data!.categories!.isEmpty) {
                        return Center(child: Text(tr('no_data')));
                      }

                      // Insert "All Services" at the top of the list.
                      snapshot.data!.categories!.insert(
                        0,
                        Categories(
                          name: NameProvider(ar: "", en: ""),
                          id: snapshot.data!.categories!.length + 1,
                        ),
                      );

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: ClampingScrollPhysics(),
                        itemCount: snapshot.data!.categories!.length,
                        itemBuilder: (BuildContext buildContext, int index) {
                          Categories category = snapshot.data!.categories![index];
                          String? categoryName = Localizations.localeOf(context).languageCode == "ar"
                              ? category.name!.ar
                              : category.name!.en;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ListTile(
                                leading: FadeInImage(
                                  image: NetworkImage(category.iconUrl ?? ''),
                                  width: 24,
                                  height: 24,
                                  placeholder: AssetImage('logo.png'),
                                ),
                                onTap: () {
                                  if (index == 0) {
                                    // Handle "All Services" tap.
                                    setState(() {
                                      _filter_by_type = "";
                                      _filter_by_type_id = "";
                                      _serviceId = category.id;
                                      Navigator.pop(context);
                                    });
                                  } else {
                                    setState(() {
                                      _filter_by_type = categoryName!;
                                      _filter_by_type_id = "&sprovider_category_id=${category.id}";
                                      _serviceId = category.id;
                                      Navigator.pop(context);
                                    });
                                  }
                                },
                                title: Text(
                                  index == 0
                                      ? tr('all_services')
                                      : categoryName!,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: index == 0 ? Colors.grey : Colors.black,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.check,
                                  color: _serviceId == category.id
                                      ? Color.fromRGBO(240, 3, 20, 1.0)
                                      : Colors.transparent,
                                ),
                              ),
                              Divider(
                                color: Colors.grey.withOpacity(0.5),
                                height: 2,
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },

        child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 20,
              ),
              Expanded(
                child: Text(
                  _filter_by_type.isEmpty
                      ? tr('all_services')
                      : _filter_by_type,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: _filter_by_type.isEmpty
                          ? Colors.grey.withOpacity(0.4)
                          : Colors.black),
                ),
                flex: 5,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.expand_less,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                    Icon(
                      Icons.expand_more,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                  ],
                ),
                flex: 1,
              ),
              SizedBox(
                width: 5,
                height: 55,
              ),
            ],
          )),
    );
  }
}

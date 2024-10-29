import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CategoryServiceEditingPage extends StatefulWidget {
  const CategoryServiceEditingPage({
    Key? key,
     this.type,
    this.items,
     this.claimId,
    this.providerId,
    this.doctorName,
     this.title,
     this.categoryId,
  }) : super(key: key);

  final String? type;
  final List<Items>? items;
  final String? claimId;
  final String? providerId;
  final String? doctorName;
  final String? title;
  final String? categoryId;

  @override
  _CategoryServiceEditingPageState createState() =>
      _CategoryServiceEditingPageState();
}

class _CategoryServiceEditingPageState
    extends State<CategoryServiceEditingPage> {
  int _current = 0;

  List<ProvidersFromTypeModelAPI> providersList = [];
  bool loadingProviders = true;
  bool loadingItems = true;
  List<PricedClaimCategoryWithProvidersModelAPI> serviceList = [];

  @override
  void initState() {
    super.initState();

    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final locationOpen = await isLocationOpen();
    if (!locationOpen) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr("open_gps")}")));
    }

    final position = await getCurrentLocation();
    final providersResponse = await getProvidersFromServices(
      context,
      widget.claimId!,
      widget.type!,
      widget.items!,
      position.longitude,
      position.latitude,
    );

    setState(() {
      providersList.add(providersResponse);
      _current = providersList[0]
          .providers!
          .indexWhere((provider) => provider.id.toString() == widget.providerId);
      loadingProviders = false;
    });

    final servicesResponse = await getPricedClaimCategoryWithProviderServices(
      context,
      widget.claimId!,
      providersList[0].providers![_current].id.toString(),
      widget.type!,
      widget.items!,
    );

    setState(() {
      serviceList.add(servicesResponse);
      loadingItems = false;
    });
  }

  @override
  Widget build(BuildContext context) {


    return WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(widget.title!),
            backgroundColor: const Color.fromRGBO(240, 3, 20, 1.0),
          ),
          floatingActionButton: loadingItems
              ? null
              : SizedBox(
            width: MediaQuery.of(context).size.width / 1.1,
            height: MediaQuery.of(context).size.height / 14,
            child: FloatingActionButton.extended(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.0),
              ),
              elevation: 2,
              onPressed: () {},
              label: InkWell(
                onTap: _confirmSelection,
                child: Container(
                  width: MediaQuery.of(context).size.width / 1.1,
                  height: MediaQuery.of(context).size.height / 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    gradient: LinearGradient(
                      colors: [
                        const Color.fromRGBO(240, 3, 20, 0.5),
                        Colors.redAccent[200]!,
                      ],
                      begin: const FractionalOffset(0.5, 0.0),
                      end: const FractionalOffset(0.0, 0.9),
                      stops: const [0.0, 1.0],
                      tileMode: TileMode.clamp,
                    ),
                  ),
                  child: Center(
                    child: Text(
                     tr('confirm'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
          body: Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(25),
                topLeft: Radius.circular(25),
              ),
            ),
            width: MediaQuery.of(context).size.width,
            child: loadingProviders
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  CarouselSlider(
                    items: providersList[0].providers!.map((provider) {
                      return Builder(
                        builder: (BuildContext context) {
                          return providerCard(context, provider, widget);
                        },
                      );
                    }).toList(),
                    options: CarouselOptions(
                      height: MediaQuery.of(context).size.height / 5,
                      initialPage: _current,
                      scrollPhysics: const BouncingScrollPhysics(),
                      enlargeCenterPage: true,
                      autoPlay: false,
                      reverse: true,
                      enableInfiniteScroll: false,
                      aspectRatio: 15.0,
                      onPageChanged: (index, reason) {
                        setState(() {
                          loadingItems = true;
                          _current = index;
                        });
                        serviceList.clear();
                        getPricedClaimCategoryWithProviderServices(
                          context,
                          widget.claimId!,
                          providersList[0]
                              .providers![index]
                              .id
                              .toString(),
                          widget.type!,
                          widget.items!,
                        ).then((response) {
                          setState(() {
                            serviceList.add(response);
                            loadingItems = false;
                          });
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  loadingItems
                      ? const Center(child: CircularProgressIndicator())
                      : serviceList[0].items!.isEmpty
                      ? Center(
                    child: Text(
                       tr('no_data')),
                  )
                      : ListView.builder(
                    itemCount: serviceList[0].items!.length,
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return _buildServiceItem(index);
                    },
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),

    );
  }

  Widget _buildServiceItem(int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          child: ListTile(
            title: Text(
              "${serviceList[0].items![index].name}",
              style: const TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Row(
              children: [
                Text(
                  "${serviceList[0].items![index].grossPrice} ",
                  style: TextStyle(
                    color: Colors.grey.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: const Color.fromRGBO(240, 3, 20, 1.0),
                  ),
                ),
                RichText(
                  text: TextSpan(
                    text: "   ${serviceList[0].items![index].finalNetPrice}",
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: " ${tr('egp')}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
            trailing: Container(
              decoration: BoxDecoration(
                color: const Color.fromRGBO(240, 3, 20, 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: const Color.fromRGBO(240, 3, 20, 0.8)),
              ),
              width: 30,
              height: 30,
              child: Checkbox(
                value: serviceList[0].items![index].check,
                onChanged: (value) {
                  setState(() {
                    serviceList[0].items![index].check = value!;
                  });
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSelection() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (prefs.getStringList("type") == null) {
      await prefs.setStringList("type", [widget.type!]);
      await prefs.setStringList("category_id", [widget.categoryId!]);
      await prefs.setStringList(
          "provider_id", [providersList[0].providers![_current].id.toString()]);
    } else {
      List<String>? type = prefs.getStringList("type");
      List<String>? categoryId = prefs.getStringList("category_id");
      List<String>? providerId = prefs.getStringList("provider_id");

      type?.add(widget.type!);
      categoryId?.add(widget.categoryId!);
      providerId?.add(providersList[0].providers![_current].id.toString());

      await prefs.setStringList("type", type!);
      await prefs.setStringList("category_id", categoryId!);
      await prefs.setStringList("provider_id", providerId!);
    }

    List<ItemsProvider> checkedList =
    serviceList[0].items!.where((i) => i.check == true).toList();

    if (checkedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Pleace check one item")));
    } else {
      await updateClaimServicesItems(
          context, widget.claimId!, widget.type!, checkedList, widget.providerId!);

      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategoriesPage(
            doctorName: widget.doctorName,
            id: widget.claimId,
          ),
        ),
      );
    }
  }

  Future<bool> _onWillPop() async {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CategoriesPage(doctorName: widget.doctorName, id: widget.claimId),
      ),
    );
    return false;
  }
}

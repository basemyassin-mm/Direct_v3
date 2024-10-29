import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UI/Prescription/ItemsCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/DrugsCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/MedicinePage.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CircleWidget.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ConfirmAction { ACCEPT, CANCEL }

class EditingDrugsWithoutProvidersPage extends StatefulWidget {
  final double? payAmount;
  final double? grossPrice;
  final List<DrugsData>? items;
  final String? claimId;

  EditingDrugsWithoutProvidersPage({
    Key? key,
    this.payAmount,
    this.grossPrice,
    this.items,
    this.claimId,
  }) : super(key: key);

  @override
  _EditingDrugsWithoutProvidersPageState createState() =>
      _EditingDrugsWithoutProvidersPageState();
}

class _EditingDrugsWithoutProvidersPageState
    extends State<EditingDrugsWithoutProvidersPage> {
  int _current = 0;
  List<ProvidersFromTypeModelAPI>? providersList;
  late List<DrugsData> drugsList;
  double totalPrice = 0.0;
  double grossPrice = 0.0;

  @override
  void initState() {
    super.initState();
    drugsList = widget.items ?? [];
    totalPrice = widget.payAmount ?? 0.0;
    grossPrice = widget.grossPrice ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(tr('confirm')),
          backgroundColor: Color.fromRGBO(240, 3, 20, 1.0),
        ),
        floatingActionButton: _buildFloatingActionButton(context),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: _buildBody(),
      ),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 1.1,
      height: MediaQuery.of(context).size.height / 14,
      child: FloatingActionButton.extended(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        elevation: 2,
        onPressed: () {},
        label: Container(
          width: MediaQuery.of(context).size.width / 1.1,
          height: MediaQuery.of(context).size.height / 14,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            gradient: LinearGradient(
              colors: [
                Color.fromRGBO(240, 3, 20, 0.5),
                Colors.redAccent[200]!,
              ],
              begin: const FractionalOffset(0.5, 0.0),
              end: const FractionalOffset(0.0, 0.9),
              stops: [0.0, 1.0],
              tileMode: TileMode.clamp,
            ),
          ),
          child: totalPrice == 0.0
              ? Container()
              : InkWell(
            child: payButtonInPay(context, totalPrice.toStringAsFixed(2),
                tr('confirm')),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DrugsCheckoutPage(
                    createClaimsDrugsList: drugsList,
                    payAmount: totalPrice.toStringAsFixed(2),
                    grossPrice: grossPrice.toStringAsFixed(2),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(25),
          topLeft: Radius.circular(25),
        ),
      ),
      width: MediaQuery.of(context).size.width,
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            drugsList.isEmpty
                ? Center(
              child: Text(
                  tr('no_data')),
            )
                : ListView.builder(
              itemCount: drugsList.length,
              shrinkWrap: true,
              physics: BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                return InkWell(
                  key: Key(index.toString()),
                  onTap: () => print(index.toString()),
                  child: _buildDrugItem(context, index),
                );
              },
            ),
            SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildDrugItem(BuildContext context, int index) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            children: <Widget>[
              drugsWidget(context, index, drugsList),
              Expanded(
                flex: 1,
                child: boxCounterWidget(index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<ConfirmAction?> _asyncConfirmDialog(BuildContext context) async {
    return showDialog<ConfirmAction>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
         tr('are_you_sure_you_want_to_delet_this_item'),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(tr('confirm')),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.ACCEPT);
              },
            ),
            TextButton(
              child: Text(tr('cancel')),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.CANCEL);
              },
            )
          ],
        );
      },
    );
  }

  Widget boxCounterWidget(int index) {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.all(Radius.circular(5.0)),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: 0,
            child: roundButton(
              Icons.add,
              BorderRadius.only(
                topRight: Radius.circular(5.0),
                bottomRight: Radius.circular(5.0),
              ),
                  () {
                setState(() {
                  if (int.parse(drugsList[index].box!) < 6) {
                    drugsList[index].box =
                        (int.parse(drugsList[index].box!) + 1).toString();
                    drugsList[index].net = (double.parse(drugsList[index].net!) +
                        double.parse(drugsList[index].netFixed!))
                        .toString();
                    drugsList[index].gross = (double.parse(drugsList[index].gross!) +
                        double.parse(drugsList[index].grossFixed!))
                        .toString();
                    totalPrice += double.parse(drugsList[index].netFixed!);
                    grossPrice += double.parse(drugsList[index].grossFixed!);
                  }
                });
              },
            ),
          ),
          Center(
            child: Text(
              drugsList[index].box!,
              style: TextStyle(
                color: Color.fromRGBO(240, 3, 20, 1.0),
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Positioned(
            left: 0,
            child: roundButton(
              Icons.remove,
              BorderRadius.only(
                topLeft: Radius.circular(5.0),
                bottomLeft: Radius.circular(5.0),
              ),
                  () async {
                if (int.parse(drugsList[index].box!) > 0) {
                  if (drugsList[index].box == "1") {
                    ConfirmAction? choose = await _asyncConfirmDialog(context);
                    if (choose == ConfirmAction.ACCEPT) {
                      _removeDrugItem(index);
                    }
                  } else {
                    _removeDrugItem(index);
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _removeDrugItem(int index) {
    setState(() {
      grossPrice -= double.parse(drugsList[index].grossFixed!);
      totalPrice -= double.parse(drugsList[index].netFixed!);
      drugsList[index].box =
          (int.parse(drugsList[index].box!) - 1).toString();
      drugsList[index].net = (double.parse(drugsList[index].net!) -
          double.parse(drugsList[index].netFixed!))
          .toString();
      drugsList[index].gross = (double.parse(drugsList[index].gross!) -
          double.parse(drugsList[index].grossFixed!))
          .toString();

      if (drugsList[index].box == "0") {
        drugsList.removeAt(index);
      }
      if (drugsList.isEmpty) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MedicinePage(),
          ),
        );
      }
    });
  }

  Future<bool> _onWillPop() async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MedicinePage(),
      ),
    );
    return false;
  }
}

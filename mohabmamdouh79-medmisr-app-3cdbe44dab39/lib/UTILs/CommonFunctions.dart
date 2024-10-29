import 'dart:async';
import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

String generateMonthNameFromDateNumber(int month) {
  List monthsInString = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sept", "Oct", "Nov", "Dec"
  ];
  return monthsInString[month - 1];
}

Future<bool> isLocationOpen() async {
  var isGpsEnabled = await Geolocator.isLocationServiceEnabled();
  return isGpsEnabled;
}

Future<Position> getCurrentLocation() async {
  Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high);
  return position;
}

Future<dynamic> convertPngToMapMarker(String url) async {
  var iconUrl = Uri.parse(url);
  var request = await http.get(iconUrl);
  var bytes = request.bodyBytes;
  return bytes;
}
void sendImages(
    BuildContext context,
    String _phone,
    String _address,
    String _description,
    List<String> imagesName,
    List<Uint8List> allDataImage,
    List<XFile> images,  // List of XFile for images picked using image_picker
    List<Uint8List> imagesFromCamera
    ) async {

  // Show loading dialog
  showDialog(
      context: context,
      builder: (context) => Center(child: CircularProgressIndicator())
  );

  // Process the images picked using image_picker
  for (int i = 0; i < images.length; i++) {
    XFile file = images[i];
    Uint8List imageData = await file.readAsBytes();  // Convert XFile to Uint8List
    imagesName.add(file.name);  // Add file name to imagesName list
    allDataImage.add(imageData);  // Add image data to allDataImage list
  }

  // Add images from the camera (already in Uint8List format)
  allDataImage.addAll(imagesFromCamera);

  // Fetch the token from SharedPreferences
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString("api_token");

  if (token != null) {
    // Make the request to your API endpoint
    requestDeliveryEndPoint(token, _phone, _address, _description, allDataImage, imagesName)
        .then((response) {
      // Check for successful response
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('send_successfully'.tr()), duration: Duration(seconds: 2)),
        );
        Timer(Duration(seconds: 1), () {
          Navigator.of(context).pushNamedAndRemoveUntil('/HomePage', (Route<dynamic> route) => false);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('send_failed'.tr()), duration: Duration(seconds: 2)),
        );
      }
    });
  }
}


Future<String?> getPhone() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString("card_number");
}

import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UploadeImagesScreen extends StatefulWidget {
  UploadeImagesScreen({Key? key, this.phone, this.patient_id})
      : super(key: key);
  final String? phone;
  final String? patient_id;
  @override
  _UploadeImagesScreenState createState() => _UploadeImagesScreenState();
}

class _UploadeImagesScreenState extends State<UploadeImagesScreen> {
  List<XFile> images = [];

  bool noConnection = false;
  List<dynamic> imagesFromCamera = [];
  String? _error;
  File? _image;
  List<dynamic> allDataImage = [];
  List<String> imagesName = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Container(
          child: Image(
            image: AssetImage("assets/logo_splash_screen.png"),
            fit: BoxFit.contain,
            height: 60,
            width: 60,
          ),
          width: 80,
          padding: EdgeInsets.only(top: 10),
        ),
        leading: Container(
          margin: EdgeInsets.only(top: 10, left: 10.0, right: 0.0, bottom: 1),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                new BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  offset: new Offset(0.0, 0.0),
                  blurRadius: 3.0,
                )
              ],
            ),
            child: IconButton(
              icon: new Icon(
                Icons.arrow_back,
                color: Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.only(left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                height: 60,
              ),
              Center(
                child: choose(),
              ),
              SizedBox(
                height: 60,
              ),
              showData(),
            ],
          ),
        ),
      ),
    );
  }
  Widget buildGridView() {
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 5,
      crossAxisSpacing: 5,
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      children: List.generate(images.length, (index) {
        XFile file = images[index]; // Use XFile instead of Asset
        return Stack(
          children: <Widget>[
            Container(
              width: 300,
              height: 300,
              child: Image.file(
                File(file.path),  // Convert XFile path to File for display
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              right: 3,
              top: 3,
              child: InkWell(
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(100.0)),
                  child: Icon(
                    Icons.clear,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onTap: () {
                  setState(() {
                    images.removeAt(index);  // Remove image from list
                  });
                },
              ),
            ),
          ],
        );
      }),
    );
  }
  Widget buildGridViewToCaptureImage() {
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 5,
      crossAxisSpacing: 5,
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      children: List.generate(imagesFromCamera.length, (index) {
        return Stack(
          children: <Widget>[
            Container(
              width: 300,
              height: 300,
              child: Image.memory(imagesFromCamera[index]),  // Display captured images
            ),
            Positioned(
              right: 3,
              top: 3,
              child: InkWell(
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(100.0)),
                  child: Icon(
                    Icons.clear,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onTap: () {
                  setState(() {
                    imagesFromCamera.removeAt(index);  // Remove image
                  });
                },
              ),
            ),
          ],
        );
      }),
    );
  }
  final ImagePicker _picker = ImagePicker();  // Create instance of ImagePicker
  Future<void> loadAssets() async {
    List<XFile>? resultList;
    String? error;

    try {
      resultList = await _picker.pickMultiImage(
        imageQuality: 50,  // You can adjust the quality
      );

      if (resultList == null) {
        error = 'No images selected';
      }
    } on PlatformException catch (e) {
      error = e.message;
    }

    if (!mounted) return;

    setState(() {
      if (resultList != null) {
        images.addAll(resultList);  // Add selected images to list
      }
      if (error == null) {
        _error = 'No Error Detected';
      }
    });
  }
  Widget viewData() {
    return Column(
      children: <Widget>[
        SizedBox(
          height: 40,
        ),
        InkWell(
          child: Center(
            child: Container(
                height: 55,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.0),
                    color: Color.fromRGBO(240, 3, 20, 1.0)),
                child: Center(
                  child: Text(
                    tr('send'),
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )),
          ),
          onTap: () async {
            try{
              var connectivityResult = await (Connectivity().checkConnectivity());
              print("Connectivity Result: $connectivityResult");
              bool hasInternet = await checkInternetConnection();
              if (hasInternet) {
                sendImages();
              } else {
                // If not connected to mobile or Wi-Fi, set noConnection to true
                print("Neither mobile data nor Wi-Fi is connected.");
                setState(() {
                  noConnection = true;
                });
              }
            }catch(e){
    // Handle any exceptions, such as SocketException or TimeoutException
    print("Error while checking internet connection: $e");
    setState(() {
    noConnection = true;
    });
    };
          },
          borderRadius: BorderRadius.circular(10),
        )
      ],
    );
  }
  void sendImages() async {
    showDialog(
      context: context,
      builder: (context) => Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Process images picked via image_picker
    for (int i = 0; i < images.length; i++) {
      XFile file = images[i];
      List<int> imageData = await File(file.path).readAsBytes();  // Convert XFile to bytes
      imagesName.add(file.name);  // Add file name
      allDataImage.add(imageData);  // Add image data
    }

    // Add camera images (already in Uint8List format)
    allDataImage.addAll(imagesFromCamera);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    createSubmitClaimEndPoint(
        prefs.getString("api_token")!, allDataImage, imagesName)
        .then((response) {
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${tr('send_successfully')}")));
        Timer(Duration(seconds: 1), () {
          Navigator.pop(context);
          Navigator.popAndPushNamed(context, "/PatientPendingApprovedPage");
        });
      } else {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${tr('send_failed')}")));
      }
    });
  }
  Widget choose() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 1,
            child: InkWell(
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: () {
                if ((imagesFromCamera.length + images.length) == 5) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${tr('images_limit')}")));
                } else {
                  try {
                    captureImage();
                  } catch (e) {}
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 3.0,
                            spreadRadius: 0.0,
                          ),
                        ]),
                    child: Icon(
                      Icons.camera,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    tr('camera'),
                    textAlign: TextAlign.right,
                  )
                ],
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: InkWell(
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: () {
                if ((imagesFromCamera.length + images.length) == 5) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${tr('images_limit')}")));
                } else {
                  loadAssets();
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 3.0,
                            spreadRadius: 0.0,
                          ),
                        ]),
                    child: Icon(
                      Icons.image,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    tr('gallery'),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Future<void> captureImage() async {
    try {
      // Pick image from the camera with specific image quality
      final XFile? pickedImage = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 10,
      );

      if (pickedImage != null) {
        // Capture current time for the image name
        final String currentTime =
            DateTime.now().millisecondsSinceEpoch.toString();

        // Read image as bytes asynchronously
        var imageSync = await pickedImage.readAsBytes();

        // Use setState to update UI with the new image
        setState(() {
          imagesFromCamera.add(imageSync);
          imagesName.add(currentTime);
          print('Image added with timestamp: $currentTime');
        });
      } else {
        // When no image is selected
        print('No image selected.');
      }
    } catch (e) {
      // Handle any errors that occur during the image capture
      print('Error occurred while selecting image: $e');
    }
  }
  Widget showData() {
    if (imagesFromCamera.length != 0 || images.length != 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          buildGridViewToCaptureImage(),
          SizedBox(
            height: 5,
          ),
          buildGridView(),
          viewData()
        ],
      );
    } else {
      return Center(
        child: Text(
          tr('please_choose_image'),
          style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black),
        ),
      );
    }
  }

  Future<bool> checkInternetConnection() async {
    try {
      // Make a lightweight GET request to a known website (Google or another stable server)
      final result = await http.get(Uri.parse('https://www.google.com'));

      // Check if the response status code is OK (200)
      if (result.statusCode == 200) {
        print("Internet connection available");
        return true;  // Internet is accessible
      } else {
        print("No internet access. Status Code: ${result.statusCode}");
        return false;  // Server reachable, but response is not OK
      }
    } catch (e) {
      print("Error while checking internet connection: $e");
      return false;  // No internet connection or request failed
    }
  }

}

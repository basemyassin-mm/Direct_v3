import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/CommonWidget.dart';
import 'package:directapp/UTILs/Validations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RequestSurgery extends StatefulWidget {
  RequestSurgery({Key? key, this.title}) : super(key: key);
  final String? title;
  @override
  _RequestSurgeryState createState() => _RequestSurgeryState();
}

class _RequestSurgeryState extends State<RequestSurgery> {
  String _address = "";
  TextEditingController _phoneController = new TextEditingController();
  String _description = "";
  List<XFile> images = [];
  List<Uint8List> imagesFromCamera = [];
  String? _error;
  File? _image;
  List<Uint8List> allDataImage = [];
  List<String> imagesName = [];
  bool noConnection = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getPhone().then((phone) {
      _phoneController.text = phone!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          tr('request_surgery'),
          style: TextStyle(
              color: Color.fromRGBO(240, 3, 20, 1.0),
              fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Container(
          margin:
              EdgeInsets.only(top: 0.0, left: 10.0, right: 5.0, bottom: 0.0),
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
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(right: 20, left: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                height: 20,
              ),
              phoneCard(),
              SizedBox(
                height: 10,
              ),
              descriptionCard(),
              SizedBox(
                height: 10,
              ),
              SizedBox(
                height: 25,
              ),
              Card(
                elevation: 1,
                child: Padding(
                  padding: EdgeInsets.only(left: 10, right: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Center(
                        child: Text(
                          tr('medical_case'),
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Center(
                        child: choose(context, loadAssets, captureImage,
                            imagesFromCamera, images),
                      ),
                      SizedBox(
                        height: 25,
                      ),
                      showData(),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              viewData(_phoneController.text, "address", _description),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
    // This trailing comma makes auto-formatting nicer for build methods.
  }

  Widget descriptionCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: TextField(
        onChanged: (val) {
          _description = val;
        },
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        maxLines: 5,
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 20, top: 15, bottom: 15, right: 20),
            hintText: tr('description')),
      ),
    );
  }

  Widget phoneCard() {
    return Card(
      margin: EdgeInsets.all(0.0),
      elevation: 0,
      color: Colors.white,
      shape: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 20,
          ),
          Expanded(
            child: TextField(
              controller: _phoneController,
              maxLength: 11,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  labelStyle: TextStyle(fontWeight: FontWeight.bold),
                  hintText: tr('mobile'),
                  counterText: ""),
            ),
          ),
          SizedBox(width: 10),
          Padding(
            padding: EdgeInsets.only(top: 5, bottom: 5),
            child: Container(
              width: 2,
              height: 50,
              color: Colors.grey.withOpacity(0.1),
            ),
          ),
          SizedBox(
            width: 10,
          ),
          Text(
            "🇪🇬  ",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
          ),
          SizedBox(
            width: 20,
            height: 55,
          ),
        ],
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
        XFile file = images[index]; // XFile replaces Asset
        return Stack(
          children: <Widget>[
            Container(
              width: 300,
              height: 300,
              child: Image.file(
                File(file.path), // Use File to load the image from XFile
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
                    borderRadius: BorderRadius.circular(100.0),
                  ),
                  child: Icon(Icons.clear, color: Colors.white, size: 20),
                ),
                onTap: () {
                  setState(() {
                    images.removeAt(index);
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
              child:
                  Image.memory(imagesFromCamera[index]), // Display camera image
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
                    borderRadius: BorderRadius.circular(100.0),
                  ),
                  child: Icon(Icons.clear, color: Colors.white, size: 20),
                ),
                onTap: () {
                  setState(() {
                    imagesFromCamera.removeAt(index);
                  });
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  final ImagePicker _picker = ImagePicker(); // Initialize ImagePicker

  Future<void> loadAssets() async {
    List<XFile>? resultList;
    String? error;

    try {
      resultList = await _picker.pickMultiImage(
        // Use pickMultiImage to pick multiple images
        imageQuality: 50, // You can adjust the image quality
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
        images.addAll(resultList); // Add selected images to the list
      }
      if (error == null) _error = 'No Error Detected';
    });
  }

  Widget viewData(String _phone, String _address, String _description) {
    return InkWell(
      child: Container(
        height: 55,
        width: MediaQuery.of(context).size.width / 1.7,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50.0),
          color: Color.fromRGBO(240, 3, 20, 1.0),
        ),
        child: Center(
          child: Text(
            tr('send'),
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ),
      onTap: () async {
        print(_phone);
        print(_address);
        print(_description);

        if (_phone.isEmpty || _description.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${'check_data_delivery'}")),
          );
        } else if (!phoneNumberValidate(_phone)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${'check_mobile'}")),
          );
        } else {
          try{
            var connectivityResult = await (Connectivity().checkConnectivity());
            print("Connectivity Result: $connectivityResult");
            bool hasInternet = await checkInternetConnection();
            if (hasInternet) {
              sendImages(
                context,
                _phone,
                _address,
                _description,
                imagesName,
                allDataImage,
                images,
                imagesFromCamera,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${'no_internet'}")),
              );
              setState(() {
                noConnection = true;
              });
            }
          }catch(e){
            print("Error while checking internet connection: $e");
            setState(() {
              noConnection = true;
            });
          }
        }
      },
      borderRadius: BorderRadius.circular(50),
    );
  }

  Future<void> captureImage() async {
    try {
      // Use the updated ImagePicker API
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 10, // Compress the image quality to 10
      );

      // Check if the image is not null (in case the user cancels the action)
      if (image != null) {
        final String currentTime =
            DateTime.now().millisecondsSinceEpoch.toString();

        // Read the image bytes asynchronously
        final imageBytes = await image.readAsBytes();

        setState(() {
          imagesFromCamera.add(imageBytes); // Store the image bytes
          imagesName.add(
              currentTime); // Store the current timestamp as the image name
          print(currentTime);
        });
      } else {
        print('No image selected.');
      }
    } catch (e) {
      print("Error capturing image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to capture image: $e')),
      );
    }
  }

  Widget showData() {
    if (imagesFromCamera.length != 0 || images.length != 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          imagesFromCamera.length != 0
              ? buildGridViewToCaptureImage()
              : Container(),
          SizedBox(
            height: 5,
          ),
          images.length != 0 ? buildGridView() : Container(),
        ],
      );
    } else {
      return Container();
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

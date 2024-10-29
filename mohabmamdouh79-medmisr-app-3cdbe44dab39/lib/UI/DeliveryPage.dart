import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:directapp/UTILs/APIs.dart';
import 'package:directapp/UTILs/CommonFunctions.dart';
import 'package:directapp/UTILs/Validations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';

class DeliveryPage extends StatefulWidget {
  DeliveryPage({Key? key, this.title}) : super(key: key);
  final String? title;
  @override
  _DeliveryPageState createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {
  String _address = "";
  TextEditingController _phoneController = new TextEditingController();
  String _request = "";

  bool noConnection = false;
  List<XFile> images = [];
  List<dynamic> imagesFromCamera = [];
  String? _error;
  File? _image;
  List<dynamic> allDataImage = [];
  List<String> imagesName = [];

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
            widget.title!,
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
                addressCard(),
                SizedBox(
                  height: 10,
                ),
                requestCard(),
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
                            widget.title!,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Center(
                          child: choose(),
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
                viewData(_phoneController.text, _address, _request),
                SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        ));
  }

  Widget addressCard() {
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
          _address = val;
        },
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        maxLines: 3,
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 20, top: 15, bottom: 15, right: 20),
            hintText: tr('address')),
      ),
    );
  }

  Widget requestCard() {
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
          _request = val;
        },
        autocorrect: false,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        smartDashesType: SmartDashesType.enabled,
        maxLines: 3,
        decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.only(left: 20, top: 15, bottom: 15, right: 20),
            hintText: tr('order')),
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
        XFile file = images[index];
        return Stack(
          children: <Widget>[
            Container(
              width: 300,
              height: 300,
              child: Image.file(
                File(file.path), // Display the image using XFile path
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
                  child: Icon(
                    Icons.clear,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onTap: () {
                  setState(() {
                    images.removeAt(index);  // Remove image from the list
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
              child: Image.memory(imagesFromCamera[index]),  // Display camera images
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
                  child: Icon(
                    Icons.clear,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onTap: () {
                  setState(() {
                    imagesFromCamera.removeAt(index);  // Remove the camera image
                  });
                },
              ),
            ),
          ],
        );
      }),
    );
  }


  final ImagePicker _picker = ImagePicker();  // Initialize ImagePicker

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
        images.addAll(resultList);  // Add selected images to the list
      }
      if (error == null) {
        _error = 'No Error Detected';
      }
    });
  }


  Widget viewData(String _phone, String _address, String _request) {
    return InkWell(
      child: Container(
          height: 55,
          width: MediaQuery.of(context).size.width / 1.7,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50.0),
              color: Color.fromRGBO(240, 3, 20, 1.0)),
          child: Center(
            child: Text(
              tr('send'),
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          )),
      onTap: () async {
        if (_phone.isEmpty || _address.isEmpty || _request.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("${tr('check_data_delivery')}")));
        } else if (_phone.isEmpty && _address.isEmpty && _request.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("${tr("check_data_delivery")}")));
        } else if (!phoneNumberValidate(_phone)) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text("${tr("check_mobile")}")));
        } else  {
          try{
            var connectivityResult = await (Connectivity().checkConnectivity());
            print("Connectivity Result: $connectivityResult");
            bool hasInternet = await checkInternetConnection();
            if (hasInternet) {
              sendImages(_phone, _address, _request);
            }else{
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text("${tr("no_internet")}")));
              setState(() {
                noConnection = true;
              });
            }
          }catch (e) {
            // Handle any exceptions, such as SocketException or TimeoutException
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


  void sendImages(String _phone, String _address, String _request) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        builder: (context) => Center(child: CircularProgressIndicator()),
        barrierDismissible: false, // Prevent dismissing the dialog accidentally
      );

      // Process each image from the list
      for (int i = 0; i < images.length; i++) {
        XFile file = images[i];
        List<int> imageData = await File(file.path).readAsBytes();  // Convert to bytes
        imagesName.add(path.basename(file.path));  // Get the file name
        allDataImage.add(imageData);  // Add image data
      }

      // Add images from camera
      allDataImage.addAll(imagesFromCamera);

      // Get API token from shared preferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? apiToken = prefs.getString("api_token");

      // Check if API token is available
      if (apiToken == null) {
        Navigator.pop(context); // Close the loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('api_token_missing'))),
        );
        return;
      }

      // Send request to the server
      final response = await requestDeliveryEndPoint(
        apiToken,
        _phone,
        _address,
        _request,
        allDataImage,
        imagesName,
      );

      // Handle the response
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('send_successfully'))),
        );

        // Close loading dialog and navigate to home page after a delay
        Timer(Duration(seconds: 1), () {
          Navigator.pop(context); // Close loading dialog
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/HomePage',
                (Route<dynamic> route) => false,
          );
        });
      } else {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('send_failed'))),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog in case of error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tr('send_failed')}: $e')),
      );
      print("Error sending images: $e");
    }
  }


  Widget choose() {
    return Container(
      margin: EdgeInsets.only(left: 50, right: 50),
      child: Center(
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
                    captureImage();
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      height: 70,
                      width: 70,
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
                        size: 30,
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
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("لا يمكنك أضافة أكثر من 5 صور")));
                  } else {
                    loadAssets();
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      height: 70,
                      width: 70,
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
                        size: 30,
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
      ),
    );
  }

  Future<void> captureImage() async {
    try {
      // Pick an image from the camera
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 10,
      );

      // If no image is picked, return early
      if (image == null) {
        print('No image selected.');
        return;
      }

      // Read the image as bytes
      final bytes = await image.readAsBytes();

      // Get the current timestamp for image name
      final String currentTime = DateTime.now().millisecondsSinceEpoch.toString();

      // Update the UI with the new image and name
      setState(() {
        imagesFromCamera.add(bytes);  // Store the byte data
        imagesName.add(currentTime);  // Store the image name
        print(currentTime);
      });
    } catch (e) {
      // Handle errors like permission issues or camera failure
      print('Error capturing image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error capturing image: $e')),
      );
    }
  }

  Widget showData() {
    if (imagesFromCamera.length != 0 || images.length != 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          imagesFromCamera.length != 0 ? buildGridViewToCaptureImage() : Container(),
          SizedBox(height: 5,),
          images.length != 0 ? buildGridView(): Container(),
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

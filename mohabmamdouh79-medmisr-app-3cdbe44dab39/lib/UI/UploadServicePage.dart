

import 'package:directapp/UTILs/APIs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
class UploadServicePage extends StatefulWidget {
  UploadServicePage({Key? key, this.calimId }) : super(key: key);
  final String? calimId;

  @override
  _UploadServicePageState createState() => _UploadServicePageState();
}

class _UploadServicePageState extends State<UploadServicePage> {
  List<XFile> images = [];
  List<dynamic> imagesFromCamera =[];
  String ?_error;
  File ?_image ;
  List<dynamic> allDataImage = [];
  List<String> imagesName = [];



  String? _pickingType;


  List<File> pdfFileList = [];

  void getFilePath() async {
    try {
      // Use FilePicker to pick files with the desired extension (e.g., "pdf")
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'], // Specify allowed file types
      );

      if (result != null && result.files.isNotEmpty) {
        // Access the file path and create a File object
        File file = File(result.files.single.path!);

        setState(() {
          pdfFileList.add(file); // Add the file to the list
        });
      } else {
        // Handle the case where the user didn't pick a file
        print('No file selected.');
      }
    } on PlatformException catch (e) {
      print("Error while picking the file: $e");
    }
  }

  @override
  void initState() {
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
          appBar:  AppBar(
            automaticallyImplyLeading: true,
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            title: Text( tr('send_medical_results'), style: TextStyle(color: Color.fromRGBO(240,3,20 , 1.0)),),
            iconTheme: IconThemeData(color: Colors.black),
          ),
          backgroundColor: Colors.white,
          body:  SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.only(left: 20 , right: 20 , top: 30),
              child: Column(

                children: <Widget>[
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: EdgeInsets.only(left: 15.0 , right: 15.0),
                      child: DropdownButton<String>(
                        elevation: 2,
                        hint: Text(tr('choose_service')),
                        value: _pickingType, // Make sure _pickingType is of type String?
                        items: <DropdownMenuItem<String>>[
                          DropdownMenuItem<String>(
                            child: Text(tr('lab')),
                            value: "lab",
                          ),
                          DropdownMenuItem<String>(
                            child: Text(tr('rad')),
                            value: "rad",
                          ),
                        ],
                        onChanged: (String? value) {
                          setState(() {
                            _pickingType = value; // Update _pickingType to handle nullable String
                            print(_pickingType);
                          });
                        },
                      )

                    ),
                  ),
                  SizedBox(height: 10,),
                  Card(
                    elevation: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(height: 60,),
                        Center(child:  choose(),),
                        SizedBox(height: 60,),
                        showData(),
                        SizedBox(height: 20,),
                      ],
                    ),
                  ),
                  SizedBox(height: 25,),
                  Card(
                    elevation: 3,
                    child: Container(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(height: 10,),
                      FloatingActionButton(
                        onPressed: (){
                          getFilePath();
                         },
                        elevation: 3,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.add , color: Colors.red,),
                      ),
                          SizedBox(height: 20,),
                          pdfFileList.length == 0 ?
                          Center(child: Text(tr('upload_prescription_files'), style: TextStyle(fontWeight: FontWeight.bold , fontSize: 20 , color: Colors.black),))
                              :
                              ListView.builder(
                                  shrinkWrap: true,
                                  physics: ScrollPhysics(),
                                  itemCount: pdfFileList.length,

                                  itemBuilder: (context , index){
                                    return Container(child: ListTile(title: Text(pdfFileList[index].path.replaceAll(pdfFileList[index].parent.path, "") , textAlign: TextAlign.right,), trailing: Text("${index + 1}" ,style: TextStyle(color: Colors.red , fontWeight: FontWeight.bold), textAlign: TextAlign.right,),));
                                  }
                                  ),

                          SizedBox(height: 20,),

                        ],
                      ),
                    ),
                  ),
                  viewData() ,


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
        XFile file = images[index];  // Use XFile from image_picker
        return Stack(
          children: <Widget>[
            Container(
              width: 300,
              height: 300,
              child: Image.file(
                File(file.path),  // Convert the XFile path to File for display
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
                  child: Icon(Icons.clear, color: Colors.white, size: 20),
                ),
                onTap: () {
                  setState(() {
                    images.removeAt(index);  // Remove image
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
              child: Image.memory(imagesFromCamera[index]),  // Display Uint8List data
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
                  child: Icon(Icons.clear, color: Colors.white, size: 20),
                ),
                onTap: () {
                  setState(() {
                    imagesFromCamera.removeAt(index);  // Remove camera image
                  });
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  final ImagePicker _picker = ImagePicker();

  Future<void> loadAssets() async {
    List<XFile>? resultList;
    String? error;

    try {
      // Use image_picker to select multiple images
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


  Widget viewData(){
    return Column(
      children: <Widget>[
        SizedBox(height: 20,),
        InkWell(
          child:Center(
            child:Container(
                height:  55,
                width: MediaQuery.of(context).size.width/1.5,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15.0) , color: Color.fromRGBO(240,3,20 , 1.0)),
                child:Center( child:  Text(tr('send') , style: TextStyle(color: Colors.white , fontSize: 18),), )
            ) ,
          ),
          onTap: () async {
            if(_pickingType == null){
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('please_choose_service')}")));
            }
            else if(pdfFileList.isEmpty  && images.isEmpty && imagesFromCamera.isEmpty){

              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('please_choose_image_file')}")));

            }else{
              var connectivityResult = await (Connectivity().checkConnectivity());
              if (connectivityResult == ConnectivityResult.mobile) {
                sendFiles();
              } else if (connectivityResult == ConnectivityResult.wifi) {
                sendFiles();
              }else{

                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('no_internet')}")));
              }
            }


          },
          borderRadius: BorderRadius.circular(10),
        ),
        SizedBox(height: 20,)

      ],
    );
  }

  void sendFiles() async {
    showDialog(
      context: context,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    // Process images picked via image_picker
    for (int i = 0; i < images.length; i++) {
      XFile file = images[i];
      List<int> imageData = await file.readAsBytes();  // Convert XFile to bytes
      imagesName.add(file.name);  // Add file name
      allDataImage.add(imageData);  // Add image data
    }

    // Add camera images (already in Uint8List format)
    allDataImage.addAll(imagesFromCamera);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("api_token");

    if (token != null) {
      // Call your upload function with the images and token
      uploadClaimResults(token, allDataImage, imagesName, pdfFileList, _pickingType!, widget.calimId!)
          .then((response) {
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('send_successfully'))),
          );
          Timer(Duration(seconds: 1), () {
            Navigator.pop(context);
            Navigator.of(context).pushNamedAndRemoveUntil('/HomePage', (Route<dynamic> route) => false);
          });
        } else {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('send_failed'))),
          );
        }
      });
    }
  }

  Widget choose(){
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
              onTap: (){
                if((imagesFromCamera.length + images.length) == 5){

                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('images_limit')}")));
                }else {
                  captureImage();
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
                        color: Colors.white ,
                        shape: BoxShape.circle ,
                        boxShadow: [BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 3.0,
                          spreadRadius: 0.0,
                        ),]
                    ),
                    child: Icon(Icons.camera , color: Colors.red, size: 40,),

                  ),
                  SizedBox(height: 10,),
                  Text(tr('camera') , textAlign: TextAlign.right,)
                ],

              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: InkWell(
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: (){
                if((imagesFromCamera.length + images.length) == 5){
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tr('images_limit')}")));
                }else {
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
                        color: Colors.white ,
                        shape: BoxShape.circle ,
                        boxShadow: [BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 3.0,
                          spreadRadius: 0.0,
                        ),]
                    ),
                    child: Icon(Icons.image , color: Colors.red, size: 40,),

                  ),
                  SizedBox(height: 10,),
                  Text(tr('gallery'), textAlign: TextAlign.right,),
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
      // Use the updated `ImagePicker().pickImage` method
      final XFile? pickedImage = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 10,
      );

      if (pickedImage != null) {
        // Generate current timestamp for image name
        final String currentTime = DateTime.now().millisecondsSinceEpoch.toString();

        // Read the image as bytes asynchronously
        final imageBytes = await pickedImage.readAsBytes();

        // Update UI using setState
        setState(() {
          imagesFromCamera.add(imageBytes);  // Add the image bytes to your list
          imagesName.add(currentTime);       // Store the current timestamp as the image name
          print('Image added with timestamp: $currentTime');
        });
      } else {
        // Handle the case when no image is selected
        print('No image selected.');
      }
    } catch (e) {
      // Catch and print any errors
      print('Error occurred while capturing image: $e');
    }
  }

  Widget showData() {
    if (imagesFromCamera.length != 0 || images.length != 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          buildGridViewToCaptureImage(),
          SizedBox(height: 5,),
          buildGridView(),
        ],
      );
    } else {
      return Center(
        child: Text(tr('upload_prescription_images') , style: TextStyle(fontWeight: FontWeight.bold , fontSize: 20 , color: Colors.black),) ,
      );
    }
  }
}

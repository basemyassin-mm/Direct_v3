import 'dart:convert';
import 'dart:io';
import 'package:directapp/UI/ForgetPassword/AddNewPassword.dart';
import 'package:directapp/UI/ForgetPassword/AddSendCodePage.dart';
import 'package:directapp/UTILs/CategoryModelAPI.dart';
import 'package:directapp/UTILs/CitiesModel.dart';
import 'package:directapp/UTILs/ClaimsResultsModelAPI.dart';
import 'package:directapp/UTILs/CreateClaimFromDrugsListModelAPI.dart';
import 'package:directapp/UTILs/GetAvailableServiceProviderModel.dart';
import 'package:directapp/UTILs/MapProviderModel.dart';
import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:directapp/UTILs/ClaimDetailsModelAPI.dart';
import 'package:directapp/UTILs/ClaimModelAPI.dart';
import 'package:directapp/UTILs/EgyptGovernoratesModelAPI.dart';
import 'package:directapp/UTILs/FinancialModelAPI.dart';
import 'package:directapp/UTILs/MedicinePageModeAPI.dart';
import 'package:directapp/UTILs/NetworkModelAPI.dart';
import 'package:directapp/UTILs/NotificationsModel.dart';
import 'package:directapp/UTILs/PricedClaimCategoryWithProvidersModelAPI.dart';
import 'package:directapp/UTILs/ProviderCategoriesModelAPI.dart';
import 'package:directapp/UTILs/ProvidersFromServicesModelAPI.dart';
import 'package:directapp/UTILs/SearchForServiceModelAPI.dart';
import 'package:directapp/UTILs/UpdateClaimItemsModelAPI.dart';
import 'package:directapp/UTILs/getAllLabServicesListModelAPI.dart';
import 'package:directapp/UTILs/nonDispensedClaimsModelAPI.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

String DOMAIN_URL = "https://www.medmisr.com";
String DOMAIN_URL_PAYMENT = "https://www.medmisr.com";
String END_POINT_API = "$DOMAIN_URL/api/v2/direct";
String END_POINT_API_PAYMENT = "$DOMAIN_URL_PAYMENT/api/v2/direct";
String getDeviceInfo() {
  if (kIsWeb) {
    return "WEB";
  } else if (Platform.isIOS) {
    return "IOS";
  } else if (Platform.isAndroid) {
    return "ANDROID";
  } else {
    return "UNKNOWN";  // For other platforms like macOS, Windows, Linux
  }
}
Future<http.Response> loginEndPoint(BuildContext context, String _mobile,
    String _password, String firebaseUserToken) async {

  var url = Uri.parse('${END_POINT_API}/auth/login'); // Use Uri.parse
  print({
    'mobile': _mobile,
    'password': _password,
    'device_token': firebaseUserToken,
    'device_info': getDeviceInfo()
  });
  var response = await http.post(
    url,
    body: {
      'mobile': _mobile,
      'password': _password,
      'device_token': firebaseUserToken,
      'device_info': getDeviceInfo()
    },
    headers: {"Content-Language": Localizations.localeOf(context).languageCode},
  );
  print("this is login api token ${response.body}");
  print(url);
  return response;
}

Future<String> getPaymentKey(BuildContext context, String amount) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Show the loading dialog
  showDialog(
    barrierDismissible:
        false, // Prevent dismissing the dialog by tapping outside
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Loading...Payemnt"),
            ],
          ),
        ),
      );
    },
  );

  var url = Uri.parse(
      'https://www.medmisr.com/api/v3/direct/payment/generateAcceptPaymentKey');
  var response = await http.post(
    url,
    body: {'amount': amount, 'api_token': prefs.get("api_token")},
    headers: {"Content-Language": Localizations.localeOf(context).languageCode},
  );

  print("THIS IS GET PAYMENT KEY : ${amount} , ${prefs.get("api_token")}");

  if (response.statusCode == 200) {
    // Hide the loading dialog once the response is received
    Navigator.pop(context);
    print(
        "This is response body get payment key : ${json.decode(response.body)}");
    // If server returns an OK response, parse the JSON and return the token.
    return json.decode(response.body)['token'];
  } else if (response.statusCode.toString().contains("401")) {
    // Hide the loading dialog once the response is received
    Navigator.pop(context);
    // Handle unauthorized response and force logout
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized access. You have been logged out.');
  } else {
    // Hide the loading dialog once the response is received
    Navigator.pop(context);
    // For any other errors, throw an exception
    throw Exception('Failed to load post');
  }
}

Future<String> generateAcceptWalletlink(
    BuildContext context, String amount) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Show the loading dialog
  showDialog(
    barrierDismissible:
        false, // Prevent dismissing the dialog by tapping outside
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Loading...wallet link"),
            ],
          ),
        ),
      );
    },
  );

  // Convert the URL string to Uri
  var url = Uri.parse('${END_POINT_API}/payment/generateAcceptWalletlink');

  var response = await http.post(
    url,
    body: {'amount': amount, 'api_token': prefs.get("api_token")},
    headers: {"Content-Language": Localizations.localeOf(context).languageCode},
  );

  if (response.statusCode == 200) {
    // Hide the loading dialog once the response is received
    Navigator.pop(context);
    // If server returns an OK response, parse the JSON and return the link
    print("this wallet link : ${response.body}");
    return json.decode(response.body)['link'];
  } else if (response.statusCode == 401) {
    // Hide the loading dialog once the response is received
    Navigator.pop(context);
    // Handle unauthorized response and force logout
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized access. You have been logged out.');
  } else {
    // Hide the loading dialog once the response is received
    Navigator.pop(context);
    // For any other errors, throw an exception
    throw Exception('Failed to load post');
  }
}

Future<http.Response?> validateMobileEndPoint(
    BuildContext context, String _mobile) async {
  // Convert the URL string to Uri
  var url = Uri.parse('${END_POINT_API}/auth/validateMobile');
  http.Response? response;

  try {
    // Perform the POST request
    response = await http.post(
      url,
      body: {'mobile': _mobile},
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );
  } catch (error) {
    // Log the error
    print("Error in validateMobileEndPoint: $error");
  }

  // Return the response (null if there was an error)
  return response;
}

Future signupEndPoint(BuildContext context, String _mobile, String _password,
    String _name, String firebaseUserToken) async {
  var url = Uri.parse('${END_POINT_API}/auth/register');
  var response = await http.post(url, body: {
    'mobile': _mobile,
    'password': _password,
    'name': _name,
    'device_token': firebaseUserToken
  }, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });
  return response;
}

Future<String?> checkoutFawry(BuildContext context, String _amount) async {
  var url = Uri.parse('${END_POINT_API}/payment/charge'); // Convert URL to Uri
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Show a loading dialog
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Processing..."),
            ],
          ),
        ),
      );
    },
  );

  var apiToken = prefs.getString("api_token"); // Fetch the API token safely
  if (apiToken == null) {
    Navigator.pop(context); // Close dialog
    throw Exception('API token not found');
  }

  var response = await http.post(
    url,
    body: {
      "api_token": apiToken,
      "amount": _amount,
      "method": "fawry",
    },
    headers: {"Content-Language": Localizations.localeOf(context).languageCode},
  );

  Navigator.pop(context); // Close dialog after receiving the response

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON and return the token
    print("this is chekout Fawry : ${response.body}");
    return json.decode(response.body)['token'].toString();
  } else if (response.statusCode == 401) {
    // Handle unauthorized access and logout
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized access. You have been logged out.');
  } else {
    // For any other errors, throw an exception
    throw Exception('Failed to complete checkout');
  }
}

Future<http.Response?> updateEndPoint(
    BuildContext context,
    String _token,
    String _firstName,
    String _lastName,
    String _mname,
    String _email,
    String _birthdate,
    String _gender,
    String firebaseUserToken) async {
  // Convert the URL to a Uri
  var url = Uri.parse('${END_POINT_API}/patients/update');

  try {
    // Perform the POST request
    var response = await http.post(
      url,
      body: {
        'api_token': _token,
        'fname': _firstName,
        'lname': _lastName,
        'mname': _mname,
        'email': _email,
        'birthdate': _birthdate,
        'gender': _gender,
        'device_token': firebaseUserToken,
      },
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    // Print and return the response
    print(response.body);
    return response;
  } catch (error) {
    // Log the error
    print("Error during updateEndPoint: $error");
    return null;
  }
}

//Info end point
Future<http.Response?> infoEndPoint(
    BuildContext context, String _token, String firebaseUserToken) async {
  // Convert the URL string to Uri
  var url = Uri.parse(
      '${END_POINT_API}/patients/info?api_token=$_token&device_token=$firebaseUserToken');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print("this is infoEndPoint :");
    // Print the URL and return the response
    print(url);
    return response;
  } catch (error) {
    // Log the error
    print("Error during infoEndPoint: $error");
    return null;
  }
}

//add address
Future getCities() async {
  var url = Uri.parse('${DOMAIN_URL}/api/v2/direct/cities');
  var response = await http.get(
    url,
    // headers: {"Content-Language":Localizations.localeOf(context).languageCode}
  );
  return json.decode(response.body);
}

Future<http.Response?> patientTransactionsHistoryEndPoint(
    BuildContext context, String _token) async {
  // Convert the URL string to Uri
  var url = Uri.parse(
      '${END_POINT_API}/patients/patientTransactionsHistory?api_token=$_token');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print("this is patientTransactionsHistoryEndPoint :");
    print(response.body);
    // Return the response if successful
    return response;
  } catch (error) {
    // Log any errors that occur
    print("Error during patientTransactionsHistoryEndPoint: $error");
    return null;
  }
}

Future updatePatientImageEndPoint(String _api_token, List<List<int>> imageData,
    List<String> imagesName) async {
  Uri uri = Uri.parse('${END_POINT_API}/patients/updatePatientImage');
  // create multipart request
  MultipartRequest request = http.MultipartRequest("POST", uri);
  request.fields['api_token'] = _api_token;
  List<MultipartFile> MLP = [];
  for (int i = 0; i < imageData.length; i++) {
    MultipartFile multipartFile = MultipartFile.fromBytes(
      'image',
      imageData[i],
      filename: imagesName[i],
      contentType: MediaType("image", "jpg"),
    );
    print(imageData[i]);
    print(imagesName[i]);
    MLP.add(multipartFile);
  }
  request.files.addAll(MLP);
  var response = await request.send();
  print(response.statusCode);
  print("this is updatePatientImageEndPoint :");
  print(response);
  return response;
}

Future uploadClaimResults(
    String _api_token,
    List<dynamic> imageData,
    List<String> imagesName,
    List<File> pdfFiles,
    String type,
    String calimId) async {
  Uri uri = Uri.parse('${END_POINT_API}/results/uploadClaimResults');
  // create multipart request
  MultipartRequest request = http.MultipartRequest("POST", uri);
  request.fields['api_token'] = _api_token;
  request.fields['claim_id'] = calimId;
  request.fields['type'] = type;
  List<MultipartFile> MLP = [];
  for (int i = 0; i < imageData.length; i++) {
    MultipartFile multipartFile = MultipartFile.fromBytes(
      'files[]',
      imageData[i],
      filename: imagesName[i],
      contentType: MediaType("image", "jpg"),
    );
    print(imageData[i]);
    print(imagesName[i]);
    MLP.add(multipartFile);
  }

  for (int i = 0; i < pdfFiles.length; i++) {
    MultipartFile multipartFile = MultipartFile.fromBytes(
        'files[]', pdfFiles[i].readAsBytesSync(),
        filename: pdfFiles[i].path, contentType: new MediaType('file', 'pdf'));

    print(multipartFile.filename);
    MLP.add(multipartFile);
  }

  request.files.addAll(MLP);
  var response = await request.send();
  print(response.statusCode);

  print("this is uploadClaimResults :");
  print(response);
  return response;
}

Future createSubmitClaimEndPoint(
    String _apiToken, List<dynamic> imageData, List<String> imagesName) async {
  Uri uri = Uri.parse('${END_POINT_API}/claims/uploadSubmitClaim');
  // create multipart request
  MultipartRequest request = http.MultipartRequest("POST", uri);

  request.fields['api_token'] = _apiToken;
  List<MultipartFile> MLP = [];

  for (int i = 0; i < imageData.length; i++) {
    MultipartFile multipartFile = MultipartFile.fromBytes(
      'images[]',
      imageData[i],
      filename: imagesName[i],
      contentType: MediaType("image", "jpg"),
    );
    print(imageData[i]);
    print(imagesName[i]);
    MLP.add(multipartFile);
  }
  request.files.addAll(MLP);
  var response = await request.send();
  print(response.statusCode);
  print("this is createSubmitClaimEndPoint :");
  print(response);
  return response;
}

Future requestDeliveryEndPoint(String _apiToken, String _phone, String _address,
    String _request, List<dynamic> imageData, List<String> imagesName) async {
  Uri uri = Uri.parse('${END_POINT_API}/delivery/requestDelivery');
  // create multipart request
  MultipartRequest request = http.MultipartRequest("POST", uri);

  request.fields['api_token'] = _apiToken;
  request.fields['phone'] = _phone;
  request.fields['address'] = _address;
  request.fields['request'] = _request;
  List<MultipartFile> MLP = [];

  for (int i = 0; i < imageData.length; i++) {
    MultipartFile multipartFile = MultipartFile.fromBytes(
      'images[]',
      imageData[i],
      filename: imagesName[i],
      contentType: MediaType("image", "jpg"),
    );
    print(imageData[i]);
    print(imagesName[i]);
    MLP.add(multipartFile);
  }
  request.files.addAll(MLP);
  var response = await request.send();
  print(response.statusCode);
  print(response.request);
  return response;
}

Future<ClaimModelAPI?> fetchClaims(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? apiToken = prefs.getString("api_token"); // Fetch the API token safely

  if (apiToken == null) {
    throw Exception('API token not found');
  }

  // Convert the URL string to Uri
  var url =
      Uri.parse('${END_POINT_API}/claims/claimsHistory?api_token=$apiToken');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON.
      return ClaimModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized access
      logoutWhenHasMultiLogin(context);
      throw Exception('Unauthorized access');
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load claims: ${response.statusCode}');
    }
  } catch (error) {
    // Log any errors that occur
    print("Error during fetchClaims: $error");
    return null; // Return null in case of an error
  }
}

Future<FinancialModelAPI?> fetchTransactions(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? apiToken = prefs.getString("api_token"); // Safely fetch the API token

  if (apiToken == null) {
    throw Exception('API token not found');
  }

  // Convert the URL string to Uri
  var url = Uri.parse(
      '${END_POINT_API}/patients/patientTransactionsHistory?api_token=${prefs.get("api_token")}');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.statusCode); // Log the response status code

    if (response.statusCode == 200) {
      print("this is fetchTransactions :");
      print(response);
      print(FinancialModelAPI.fromJson(json.decode(response.body)));
      // If server returns an OK response, parse the JSON.
      return FinancialModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized access
      logoutWhenHasMultiLogin(context);
      throw Exception('Unauthorized access');
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load transactions: ${response.statusCode}');
    }
  } catch (error) {
    // Log any errors that occur
    print("Error during fetchTransactions: $error");
    return null; // Return null in case of an error
  }
}

Future<EgyptGovernoratesModelAPI?> fetchGovernment(BuildContext context) async {
  // Convert the URL string to Uri
  var url = Uri.parse('${END_POINT_API}/network/getEgyptGovernorates');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON.
      print(response.body);
      return EgyptGovernoratesModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized access
      logoutWhenHasMultiLogin(context);
      throw Exception('Unauthorized access');
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load governorates: ${response.statusCode}');
    }
  } catch (error) {
    // Log any errors that occur
    print("Error during fetchGovernment: $error");
    return null; // Return null in case of an error
  }
}

Future<EgyptGovernoratesModelAPI?> fetchCities(
    BuildContext context, String governmentId) async {
  // Convert the URL string to Uri
  var url =
      Uri.parse('${END_POINT_API}/getEgyptCities?governorate_id=$governmentId');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON.
      print(response.body);
      return EgyptGovernoratesModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized access
      logoutWhenHasMultiLogin(context);
      throw Exception('Unauthorized access');
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load cities: ${response.statusCode}');
    }
  } catch (error) {
    // Log any errors that occur
    print("Error during fetchCities: $error");
    return null; // Return null in case of an error
  }
}

Future<ProviderCategoriesModelAPI> fetchProvidersCategory(
    BuildContext context) async {
  var url = Uri.parse('${END_POINT_API}/network/getProviderCategories');
  var response = await http.get(
    url,
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return ProviderCategoriesModelAPI.fromJson(json.decode(response.body));
  } else if (response.statusCode.toString().contains("401") == true) {
    logoutWhenHasMultiLogin(context);
  } else {
    // If that response was not OK, throw an error.

    throw Exception('Failed to load post');
  }
  return null!;
}

Future<NetworkModelAPI?> fetchNetwork(String _url, BuildContext context) async {
  // Construct the URL and convert to Uri
  var url = Uri.parse('${END_POINT_API}/network/$_url');

  try {
    // Perform the GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON.
      return NetworkModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized access
      logoutWhenHasMultiLogin(context);
      throw Exception('Unauthorized access');
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load network data: ${response.statusCode}');
    }
  } catch (error) {
    // Log any errors that occur
    print("Error during fetchNetwork: $error");
    return null; // Return null in case of an error
  }
}

Future<ClaimDetailsModelAPI?> fetchClaimDetails(BuildContext context, String _id) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url = '${END_POINT_API}/claims/getClaimInfo';

  // Retrieve the API token and validate it
  String? apiToken = prefs.getString("api_token");
  if (apiToken == null) {
    print("API token is missing");
    return null;
  }
   apiToken = prefs.getString("api_token") ?? '';
  String fullUrl = '$url?api_token=$apiToken&id=$_id';
  print('Full URL (for debugging): $fullUrl');

  try {
    var response = await http.post(
      Uri.parse(url),
      body: {
        'api_token': apiToken,
        'id': _id,
      },
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
        "Content-Type": "application/x-www-form-urlencoded",
      },
    );

    if (response.statusCode == 200) {
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      return ClaimDetailsModelAPI.fromJson(json.decode(response.body));

    } else if (response.statusCode == 401) {
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      logoutWhenHasMultiLogin(context);
    } else {
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      print(response.body);
      throw Exception('Failed to load post');
    }
  } catch (e) {
    print(e);

  }

  return null;
}



Future patientAddPromoCode(
    BuildContext context, String token, String code) async {
  var url = Uri.parse('${END_POINT_API}/patients/addPromoCode');
  var response = await http.post(url, body: {
    'api_token': token,
    "code": code
  }, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });

  return response;
}

Future<MapProviderModel> fetchProviderForMap(
    BuildContext context, LatLng userLatLang, String provider) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var apiToken = await prefs.get("api_token");
  var url = Uri.parse(
      '${END_POINT_API}/network/getNearestProvider?lat=${userLatLang.latitude}&long=${userLatLang.longitude}&api_token=$apiToken&provider=$provider&distance=2');
  var response = await http.get(url, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });
  print(url);
  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return MapProviderModel.fromJson(json.decode(response.body));
  } else {
    // If that response was not OK, throw an error.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('error'.tr()),
        duration: Duration(seconds: 2), // Customize duration if needed
        backgroundColor: Colors.red, // Customize background color
      ),
    );
    throw Exception('Failed to load post');
  }
}

Future<NotificationsModel> getAllNotifications(
    BuildContext context, String url) async {
  var parsedUrl = Uri.parse(url);
  var locale = Localizations.localeOf(context).languageCode;

  try {
    var response = await http.get(
      parsedUrl,
      headers: {
        "Content-Language": locale,
      },
    );

    if (response.statusCode == 200) {
      print(response.body);
      return NotificationsModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
      // You might want to return an empty NotificationsModel or throw an error
      return NotificationsModel(); // Or handle it in another way if applicable
    } else {
      throw Exception('Failed to load notifications: ${response.statusCode}');
    }
  } catch (e) {
    // Handle the error and ensure you return a valid NotificationsModel
    throw Exception('Error fetching notifications: $e');
  }
}

Future getNotificationCount(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url = Uri.parse(
      '${END_POINT_API}/notifications/getAllCount?api_token=${prefs.get("api_token")}');
  var response = await http.get(url, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    print(response.body);
    return json.decode(response.body)["notifications_count"].toString();
  } else if (response.statusCode.toString().contains("401") == true) {
    logoutWhenHasMultiLogin(context);
  } else {
    // If that response was not OK, throw an error.
    throw Exception('Failed to load post');
  }
}

Future markAsRead(BuildContext context, String id) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url =
      Uri.parse('${END_POINT_API}/notifications/markAsRead'); // Use Uri.parse
  var response = await http.post(
    url,
    body: {
      'api_token': prefs.getString("api_token"), // Use getString for safety
      'id': id,
    },
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, return the parsed JSON
    return json.decode(response.body);
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // Show a SnackBar instead of a Toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')), // Assuming you are using easy_localization
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception(
        'Failed to mark notification as read: ${response.statusCode}');
  }
}

Future markAllAsRead(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url = Uri.parse(
      '${END_POINT_API}/notifications/markAllAsRead'); // Use Uri.parse
  var response = await http.post(
    url,
    body: {
      'api_token': prefs.getString("api_token"), // Use getString for safety
    },
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, return the parsed JSON
    return json.decode(response.body);
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // Show a SnackBar instead of a Toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')), // Assuming you're using easy_localization
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception(
        'Failed to mark all notifications as read: ${response.statusCode}');
  }
}

Future<void> resetPassword(
    BuildContext context, String oldPassword, String newPassword) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url = Uri.parse('${END_POINT_API}/auth/changePassword'); // Use Uri.parse
  var response = await http.post(
    url,
    body: {
      'api_token': prefs.getString("api_token"), // Use getString for safety
      'password': oldPassword,
      'new_password': newPassword,
    },
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("لقد تم إرسال طلبك"),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pushReplacementNamed(context, "/HomePage");
    return json.decode(response.body);
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // Show an error SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to reset password: ${response.statusCode}');
  }
}

Future<void> forgetPassword(BuildContext context, String mobile) async {
  var url = Uri.parse('${END_POINT_API}/auth/forgetPassword'); // Use Uri.parse
  var response = await http.post(
    url,
    body: {'mobile': mobile},
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response
    print(json.decode(response.body));
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddSendCodePage(mobile: mobile),
      ),
    );
    return json.decode(response.body);
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // Show an error SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to send request: ${response.statusCode}');
  }
}

Future<void> forgetPasswordCodeConfirm(
    BuildContext context, String code, String mobile) async {
  var url = Uri.parse(
      '${END_POINT_API}/auth/forgetPasswordCodeConfirm'); // Use Uri.parse
  var response = await http.post(
    url,
    body: {'code': code, 'mobile': mobile},
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response
    print(response.body);
    var responseData = json.decode(response.body);

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(responseData['message']),
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AddNewPassword(token: responseData['api_token']),
      ),
    );
    return responseData;
  } else if (response.statusCode == 422) {
    // Handle invalid code error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("الكود خاطىء"),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // Show error message
    print(response.body);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to load post');
  }
}

Future<void> deleteAdressesEndPoint(
    {required BuildContext context,
    required String api_token,
    required String id}) async {
  var url =
      Uri.parse('${END_POINT_API}/patients/deleteAddress'); // Use Uri.parse
  print(url);

  var response = await http.post(
    url,
    body: {
      "api_token": api_token,
      "id": id,
    },
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response
    print(response.body);
    // Optionally, you can return the response or handle it here
    return json.decode(response.body);
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // Show error message
    print(response.body);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to load post');
  }
}

Future addAddressEndPoint({
  required BuildContext context,
  required String api_token,
  required String city_id,
  required String governorate_id,
  required String area_id,
  required String street,
  required String building_number,
  required String apartment_number,
  required String floor_number,
}) async {
  var url = Uri.parse('${END_POINT_API}/patients/addAddress');

  // Show loading dialog
  showDialog(
    context: context,
    barrierDismissible: false, // Prevent dismissing the dialog on tap outside
    builder: (context) => Center(child: CircularProgressIndicator()),
  );

  try {
    var response = await http.post(
      url,
      body: {
        "api_token": api_token,
        "city_id": city_id,
        "area_id": area_id,
        "governorate_id": governorate_id,
        "street": street,
        "building_number": building_number,
        "apartment_number": apartment_number,
        "floor_number": floor_number,
      },
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    // Dismiss the dialog
    Navigator.of(context).pop(); // Close the dialog

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(json.decode(response.body)['message']),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacementNamed(context, "/Edit_Profile_Page");
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      print(response.body);
      throw Exception('Failed to load post');
    }
  } catch (e) {
    // Ensure the dialog is dismissed in case of an error
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to load post: $e');
  }
}

Future changeForgottenPassword(
  BuildContext context,
  String apiToken,
  String newPassword,
) async {
  var url = Uri.parse('${END_POINT_API}/auth/changeForgottenPassword');
  print("$newPassword");
  print("$apiToken");

  // Show loading dialog
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => Center(child: CircularProgressIndicator()),
  );

  try {
    var response = await http.post(
      url,
      body: {'api_token': apiToken, 'password': newPassword},
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    // Dismiss the loading dialog
    Navigator.of(context).pop();

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("تم التعديل"),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
          '/Splash_Screen_Page', (Route<dynamic> route) => false);
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load post');
    }
  } catch (e) {
    // Ensure the dialog is dismissed in case of an error
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to load post: $e');
  }
}

Future<SearchForServiceModelAPI> getSearchForService(
    BuildContext context, String query) async {
  var url = Uri.parse('${END_POINT_API}/network/searchForService?query=$query');

  var response = await http.get(url, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return SearchForServiceModelAPI.fromJson(json.decode(response.body));
  } else {
    // If that response was not OK, throw an error.
    print(response.body);
    throw Exception('Failed to load post');
  }
}

Future<GetAvailableServiceProviderModel> getAvailableServiceProvider(
  BuildContext context,
  String id,
  String type,
) async {
  var url = Uri.parse(
      '${END_POINT_API}/network/getAvailableServiceProvider?id=$id&type=$type');
  print(url);

  var response = await http.get(
    url,
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    print(response.body);
    return GetAvailableServiceProviderModel.fromJson(
        json.decode(response.body));
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized request');
  } else {
    // If that response was not OK, throw an error.
    throw Exception('Failed to load post: ${response.body}');
  }
}

Future<ClaimsResultsModelAPI> getClaimsResults(
    BuildContext context, String claimId) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url = Uri.parse(
      '${END_POINT_API}/results/getClaimsResults?api_token=${prefs.get("api_token")}&claim_id=$claimId');

  var response = await http.get(
    url,
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return ClaimsResultsModelAPI.fromJson(json.decode(response.body));
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized request');
  } else {
    // If that response was not OK, throw an error.
    throw Exception('Failed to load post: ${response.body}');
  }
}

Future<NonDispensedClaimsModelAPI> nonDispensedClaims(
    BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url = Uri.parse(
      '${END_POINT_API}/claims/nonDispensedClaims?api_token=${prefs.get("api_token")}');

  var response = await http.get(
    url,
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  print(url);

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return NonDispensedClaimsModelAPI.fromJson(json.decode(response.body));
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized request');
  } else {
    // If that response was not OK, throw an error.
    throw Exception('Failed to load post: ${response.body}');
  }
}

Future<void> updateClaimDoctorName(
    BuildContext context, String doctorName, String claimId) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  showDialog(
    context: context,
    builder: (context) => Center(
      child: CircularProgressIndicator(),
    ),
  );
  var url = Uri.parse('${END_POINT_API}/claims/updateClaimDoctorName');
  var response = await http.post(
    url,
    body: {
      'api_token': prefs.get("api_token"),
      'doctor_name': doctorName,
      'claim_id': claimId,
    },
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  Navigator.of(context).pop(); // Hide the dialog after receiving the response

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return json.decode(response.body);
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // If that response was not OK, show an error message.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to update claim doctor name: ${response.body}');
  }
}

/////CHECK THIS AGAIN
Future<CategoryModelAPI> fetchCategories(
    BuildContext context, String id) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the base URL
  var url = Uri.parse(
      '${END_POINT_API}/claims/getPricedClaim?api_token=${prefs.get("api_token")}&id=$id');

  // Append pricing providers if they exist
  if (prefs.getStringList("type") != null) {
    List<String> types = prefs.getStringList("type")!;
    List<String> categoryIds = prefs.getStringList("category_id")!;
    List<String> providerIds = prefs.getStringList("provider_id")!;

    print(types.length);
    for (int item = 0; item < types.length; item++) {
      url = url.replace(
        queryParameters: {
          ...url.queryParameters,
          'pricing_providers':
              '[{"type":"${types[item]}","category_id":${categoryIds[item]},"provider_id":${providerIds[item]}}]',
        },
      );
    }
  }

  print(url.toString());
  var response = await http.get(
    url,
    headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    },
  );

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    return CategoryModelAPI.fromJson(json.decode(response.body));
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
  } else {
    // If that response was not OK, show an error message.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    throw Exception('Failed to load categories');
  }

  // Add a default return statement (null is allowed if using nullable type)
  throw Exception('Failed'); // Or throw an Exception
}

Future logout(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  showDialog(
    context: context,
    builder: (context) => Center(
      child: CircularProgressIndicator(),
    ),
  );

  var url = Uri.parse('${END_POINT_API}/auth/logout');
  var response = await http.post(url, body: {
    'api_token': prefs.get("api_token")
  }, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });

  print(response.statusCode);
  Navigator.of(context).pop();
  if (response.statusCode == 200) {
    print(json.decode(response.body));
    return json.decode(response.body);
  } else {
    Navigator.of(context).pop();

    throw Exception('Failed to load post');
  }
}

Future<ProvidersFromTypeModelAPI> getProvidersFromServices(
    BuildContext context,
    String claimId,
    String type,
    List<Items> servicesList,
    double long,
    double lat) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/network/getNearestProviderWithType?claim_id=$claimId&type=$type&api_token=${prefs.get("api_token")}&lat=$lat&long=$long');

  // Append services to the URL
  for (int item = 0; item < servicesList.length; item++) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[]': '${servicesList[item].id}',
      },
    );
  }

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON.
      return ProvidersFromTypeModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load providers');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred while fetching providers: $e');
  }

  // Return a default value to satisfy the return type requirement
  return Future.error('No valid response received');
}

Future<ProvidersFromTypeModelAPI> getProvidersFromDrugs(
    BuildContext context,
    String claimId,
    String type,
    List<Items> drugsList,
    double long,
    double lat) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/network/getNearestProviderWithType?claim_id=$claimId&type=$type&api_token=${prefs.get("api_token")}&lat=$lat&long=$long');

  // Append drugs to the URL
  for (int item = 0; item < drugsList.length; item++) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[${drugsList[item].id}][pack]': '${drugsList[item].pack}',
        'items[${drugsList[item].id}][box]': '${drugsList[item].box}',
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON.
      return ProvidersFromTypeModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load providers');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred while fetching providers: $e');
  }

  // Return a default value to satisfy the return type requirement
  return Future.error('No valid response received');
}

Future<ProvidersFromTypeModelAPI> getProvidersFromDrugsOnMapPage(
    BuildContext context,
    String type,
    List<DrugsData> drugsList,
    double long,
    double lat) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/network/getNearestProviderWithType?type=$type&api_token=${prefs.get("api_token")}&lat=$lat&long=$long');

  // Append drugs to the URL
  for (int item = 0; item < drugsList.length; item++) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[${drugsList[item].id}][pack]': '0',
        'items[${drugsList[item].id}][box]': '1',
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      var providers =
          ProvidersFromTypeModelAPI.fromJson(json.decode(response.body));
      if (providers.providers!.isEmpty) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('no_providers')),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return providers;
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load providers');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred while fetching providers: $e');
  }

  // Return a default value to satisfy the return type requirement
  return Future.error('No valid response received');
}

Future<ProvidersFromTypeModelAPI> getProvidersFromServicesOnMapPage(
    BuildContext context,
    String type,
    List<DataServices> listItems,
    double long,
    double lat) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/network/getNearestProviderWithType?type=$type&api_token=${prefs.get("api_token")}&lat=$lat&long=$long');

  // Append services to the URL
  for (int item = 0; item < listItems.length; item++) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[]': listItems[item].id.toString(),
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // Parse the JSON response
      var providers =
          ProvidersFromTypeModelAPI.fromJson(json.decode(response.body));
      return providers;
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load providers');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred while fetching providers: $e');
  }

  // Return a default value to satisfy the return type requirement
  return Future.error('No valid response received');
}

Future<PricedClaimCategoryWithProvidersModelAPI>
    getPricedClaimCategoryWithProviderDrugsPage(BuildContext context,
        String providerId, String type, List<DrugsData> listItems) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/claims/getPricedClaimCategoryWithProvider?type=$type&api_token=${prefs.get("api_token")}&provider_id=$providerId');

  // Append drugs to the URL
  for (int item = 0; item < listItems.length; item++) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[${listItems[item].id}][pack]': listItems[item].pack.toString(),
        'items[${listItems[item].id}][box]': listItems[item].box.toString(),
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // Parse the JSON response
      return PricedClaimCategoryWithProvidersModelAPI.fromJson(
          json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load priced claim category');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception(
        'An error occurred while fetching priced claim category: $e');
  }

  // This return statement is for safety, although it should not be reached.
  return Future.error('No valid response received');
}

Future<PricedClaimCategoryWithProvidersModelAPI>
    getPricedClaimCategoryWithProviderServicesPage(BuildContext context,
        String providerId, String type, List<DataServices> listItems) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/claims/getPricedClaimCategoryWithProvider?type=$type&api_token=${prefs.get("api_token")}&provider_id=$providerId');

  // Append services to the URL
  for (int item = 0; item < listItems.length; item++) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[]': listItems[item].id.toString(),
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // Parse the JSON response
      return PricedClaimCategoryWithProvidersModelAPI.fromJson(
          json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load priced claim category');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception(
        'An error occurred while fetching priced claim category: $e');
  }

  // This return statement is for safety, although it should not be reached.
  return Future.error('No valid response received');
}

Future<PricedClaimCategoryWithProvidersModelAPI>
    getPricedClaimCategoryWithProviderDrugs(
        BuildContext context,
        String claimId,
        String providerId,
        String type,
        List<Items> listItems) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/claims/getPricedClaimCategoryWithProvider?id=$claimId&type=$type&api_token=${prefs.get("api_token")}&provider_id=$providerId');

  // Append items to the URL
  for (var item in listItems) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[${item.id}]': '{"pack":${item.pack},"box":${item.box}}'
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // Parse the JSON response
      return PricedClaimCategoryWithProvidersModelAPI.fromJson(
          json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load priced claim category');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception(
        'An error occurred while fetching priced claim category: $e');
  }

  // This return statement is for safety, although it should not be reached.
  return Future.error('No valid response received');
}

Future<PricedClaimCategoryWithProvidersModelAPI>
    getPricedClaimCategoryWithProviderServices(
        BuildContext context,
        String claimId,
        String providerId,
        String type,
        List<Items> listItems) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/claims/getPricedClaimCategoryWithProvider?id=$claimId&type=$type&api_token=${prefs.get("api_token")}&provider_id=$providerId');

  // Append items to the URL
  for (var item in listItems) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[]': item.id.toString(),
      },
    );
  }

  print(url);

  try {
    // Make the HTTP GET request
    var response = await http.get(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // Parse the JSON response
      return PricedClaimCategoryWithProvidersModelAPI.fromJson(
          json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load priced claim category');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception(
        'An error occurred while fetching priced claim category: $e');
  }

  // This return statement is for safety, although it should not be reached.
  return Future.error('No valid response received');
}

Future<UpdateClaimModelAPI> updateClaimDrugsItems(
    BuildContext context,
    String claimId,
    String type,
    List<ItemsProvider> listItems,
    String providerId) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  showDialog(
    context: context,
    builder: (context) => Center(
      child: CircularProgressIndicator(),
    ),
  );

  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/claims/updateClaimItems?claim_id=$claimId&type=$type&api_token=${prefs.get("api_token")}');

  // Append items to the URL
  for (var item in listItems) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[${item.id}][calculated_quantity_pack]': item.pack.toString(),
        'items[${item.id}][calculated_quantity_box]': item.box.toString(),
        'provider_id': providerId,
      },
    );
  }

  print(url);

  try {
    // Make the HTTP POST request
    var response = await http.post(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON
      Navigator.of(context).pop();
      return UpdateClaimModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load post');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred while updating claim drugs items: $e');
  }

  // This return statement is for safety, although it should not be reached.
  return Future.error('No valid response received');
}

Future<UpdateClaimModelAPI> updateClaimServicesItems(
    BuildContext context,
    String claimId,
    String type,
    List<ItemsProvider> servicesList,
    String providerId) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  showDialog(
    context: context,
    builder: (context) => Center(
      child: CircularProgressIndicator(),
    ),
  );
  // Construct the URL
  var url = Uri.parse(
      '$END_POINT_API/claims/updateClaimItems?claim_id=$claimId&type=$type&api_token=${prefs.get("api_token")}&provider_id=$providerId');

  // Append items to the URL
  for (var item in servicesList) {
    url = url.replace(
      queryParameters: {
        ...url.queryParameters,
        'items[]': item.id.toString(),
      },
    );
  }

  print(url);

  try {
    // Make the HTTP POST request
    var response = await http.post(
      url,
      headers: {
        "Content-Language": Localizations.localeOf(context).languageCode,
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      // If server returns an OK response, parse the JSON
      Navigator.of(context).pop();
      return UpdateClaimModelAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      logoutWhenHasMultiLogin(context);
    } else {
      // If that response was not OK, show an error message
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load post');
    }
  } catch (e) {
    // Handle any exceptions that occur during the request
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception(
        'An error occurred while updating claim services items: $e');
  }

  // This return statement is for safety, although it should not be reached.
  return Future.error('No valid response received');
}

Future<MedicinePageModeAPI> getAllDrugs(
    BuildContext context, String url) async {
  try {
    // Perform HTTP GET request
    var response = await http.get(Uri.parse(url), headers: {
      "Content-Language": Localizations.localeOf(context).languageCode,
    });

    if (response.statusCode == 200) {
      // If the server returns an OK response, parse the JSON.
      print(response.body);
      return MedicinePageModeAPI.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized response (e.g., user logged out or token expired)
      logoutWhenHasMultiLogin(context);
    } else {
      // Handle other unsuccessful responses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load data');
    }
  } catch (e) {
    // Catch and handle exceptions (e.g., network errors)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred: $e');
  }

  // Return a fallback value in case of an unhandled situation
  return Future.error('Unexpected error occurred');
}

Future<GetAllLabServicesList> getAllServices(
    BuildContext context, String url) async {
  try {
    // Perform HTTP GET request
    var response = await http.get(Uri.parse(url), headers: {
      "Content-Language": Localizations.localeOf(context).languageCode
    });

    if (response.statusCode == 200) {
      // If the server returns an OK response, parse the JSON.
      return GetAllLabServicesList.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Handle unauthorized response (e.g., user logged out or token expired)
      logoutWhenHasMultiLogin(context);
    } else {
      // Handle other unsuccessful responses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error')),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      throw Exception('Failed to load services');
    }
  } catch (e) {
    // Catch and handle exceptions (e.g., network errors)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('error')),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
    print('Error: $e');
    throw Exception('An error occurred: $e');
  }

  // Return a fallback value in case of an unhandled situation
  return Future.error('Unexpected error occurred');
}

Future<CreateClaimFromDrugsListModelAPI> createClaimFromDrugsList(
    BuildContext context, List<DrugsData> listItems) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // ProgressDialog dialog = new ProgressDialog(context, ProgressDialogType.Normal);
  var url =
      '$END_POINT_API/store/createClaimFromDrugsList?api_token=${prefs.get("api_token")}';
  for (int item = 0; item < listItems.length; item++) {
    url +=
        "&items[${listItems[item].id.toString()}][calculated_quantity_pack]=0&items[${listItems[item].id.toString()}][calculated_quantity_box]=${listItems[item].box.toString()}";
  }
  print(url);
  var response = await http.get(Uri.parse(url), headers: {
    "Content-Language": Localizations.localeOf(context).languageCode
  });
  print(response.body);

  if (response.statusCode == 200) {
    // If server returns an OK response, parse the JSON.
    //  dialog.hide();
    print(
        CreateClaimFromDrugsListModelAPI.fromJson(json.decode(response.body)));
    return CreateClaimFromDrugsListModelAPI.fromJson(
        json.decode(response.body));
  } else if (response.statusCode.toString().contains("401") == true) {
    //   dialog.hide();
    logoutWhenHasMultiLogin(context);
  } else {
    //  dialog.hide();
    // If that response was not OK, throw an error.
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("${tr('error')}")));
    Navigator.pop(context);
    throw Exception('Failed to load post');
  }
  return json.decode(response.body);
}

Future<CreateClaimFromDrugsListModelAPI> createClaimFromServicesList(
    BuildContext context, List<DataServices> listItems) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var url =
      '$END_POINT_API/claims/createClaimFromServicesList?api_token=${prefs.get("api_token")}';

  for (int item = 0; item < listItems.length; item++) {
    url += "&items[]=${listItems[item].id.toString()}";
  }

  print(url);

  var uri = Uri.parse(url);
  var response = await http.post(uri, headers: {
    "Content-Language": Localizations.localeOf(context).languageCode,
  });

  print(response.body);

  if (response.statusCode == 200) {
    // Parse the JSON if the response is OK.
    return CreateClaimFromDrugsListModelAPI.fromJson(
        json.decode(response.body));
  } else if (response.statusCode == 401) {
    logoutWhenHasMultiLogin(context);
    throw Exception('Unauthorized');
  } else {
    // Show an error message using a Snackbar.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr('error'),
        ),
      ),
    );
    throw Exception('Failed to load post');
  }
}

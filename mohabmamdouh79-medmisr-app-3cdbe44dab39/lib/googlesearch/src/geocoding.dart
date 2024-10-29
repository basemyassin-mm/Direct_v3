

part of search_map_place;

class Geocoding {
  Geocoding({this.apiKey, this.language = 'en'}); // Assign language correctly

  String? apiKey;
  String? language;

  Future<dynamic> getGeolocation(String address) async {
    // Replace spaces with '+'
    String trimmedAddress = address.replaceAll(' ', '+');

    final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/geocode/json?address=$trimmedAddress&key=$apiKey&language=$language");

    // Make the HTTP GET request
    final response = await http.get(url);

    // Check for a successful response
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      // Handle the geolocation response
      if (json["error_message"] == null) {
        return Geolocation.fromJSON(json); // Assuming you have this method
      } else {
        var error = json["error_message"];
        if (error == "This API project is not authorized to use this API.") {
          error +=
          " Make sure both the Geolocation and Geocoding APIs are activated on your Google Cloud Platform.";
        }
        throw Exception(error);
      }
    } else {
      throw Exception("Failed to fetch geolocation data. Status code: ${response.statusCode}");
    }
  }
}

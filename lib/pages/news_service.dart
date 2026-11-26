import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsService {
  final String apiKey = "30479c4122c4d1003ec0fed32b732e65";
  final String baseUrl = "https://gnews.io/api/v4/search";

  Future<List<dynamic>> fetchWomenSafetyNews({String location = "mumbai"}) async {
    final query = "women safety OR women empowerment OR gender violence OR harassment OR assault";
    final url = "$baseUrl?q=${Uri.encodeComponent(query)}&lang=en&country=in&token=$apiKey";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data["articles"];
    } else {
      throw Exception("Failed to load news");
    }
  }
}

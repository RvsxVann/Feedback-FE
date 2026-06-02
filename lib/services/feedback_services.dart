import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class FeedbackServices {
  Future<void> createFeedback(String text, int categoryId ) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.feedback);

    final response = await http.post(
      url,
      headers: {
        "Content-Type" : "application/json"
      },
      
      body: jsonEncode({
        "text" : text,
        "category_id" : categoryId,
      }),
     );

     if (response.statusCode !=200 && response.statusCode != 201) {
      throw Exception("Gagal kirim feedback!");
     }
  }
}


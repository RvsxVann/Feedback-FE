import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthServices {
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.login);

    final response = await http.post(
      url,
      headers: {
        "Content-Type" : "application/json"
      },
      body: jsonEncode({
        "email": email,
        "password": password
      })
    );

    final data = jsonDecode(response.body);
    final token = data["data"] != null ? data["data"]["token"] : data["token"];

    if (response.statusCode == 200 && token != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", token);

      return data;
    } else {
      throw Exception("Login gagal : ${response.body}");
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }
}
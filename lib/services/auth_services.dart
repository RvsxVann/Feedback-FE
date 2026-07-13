import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthServices {
  static const _tokenKey = 'auth_token';
  static const _nameKey = 'user_name';
  static const _emailKey = 'user_email';
  static const _roleKey = 'user_role';

  Future<Map<String, String>> jsonHeaders({bool withAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Map<String, dynamic>> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_nameKey) ?? '',
      'email': prefs.getString(_emailKey) ?? '',
      'role': prefs.getString(_roleKey) ?? '',
    };
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> _saveSession(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_nameKey, user['name'] ?? '');
    await prefs.setString(_emailKey, user['email'] ?? '');
    await prefs.setString(_roleKey, user['role'] ?? '');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_roleKey);
  }

  Future<void> register(String name, String email, String password) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.register);
    final response = await http.post(
      url,
      headers: await jsonHeaders(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 201) {
      throw Exception(body['message'] ?? 'Gagal registrasi');
    }
  }

  Future<void> login(String email, String password) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.login);
    final response = await http.post(
      url,
      headers: await jsonHeaders(),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Login gagal');
    }

    final token = body['data']?['token'];
    if (token == null || token.toString().isEmpty) {
      throw Exception('Token tidak ditemukan');
    }

    final user = await me(token: token.toString());
    await _saveSession(token.toString(), user);
  }

  Future<Map<String, dynamic>> me({String? token}) async {
    token ??= await getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Token tidak tersedia');
    }

    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.authMe);
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil profil');
    }

    final user = body['data']?['user'];
    if (user == null) {
      throw Exception('Data user tidak ditemukan');
    }

    return {
      'name': user['name'] ?? '',
      'email': user['email'] ?? '',
      'role': user['role'] ?? '',
    };
  }

  Future<void> createTeacher(String name, String email, String password) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.teacherUsers);
    final response = await http.post(
      url,
      headers: await jsonHeaders(withAuth: true),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 201) {
      throw Exception(body['message'] ?? 'Gagal membuat teacher');
    }
  }

  Future<List<Map<String, dynamic>>> getAllUsers({String? role}) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.authUsers);
    final queryParams = <String, String>{};
    if (role != null) {
      queryParams['role'] = role;
    }

    final response = await http.get(
      url.replace(queryParameters: queryParams),
      headers: await jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil data users');
    }

    final List data = body['data'] ?? [];
    return data.cast<Map<String, dynamic>>();
  }
}

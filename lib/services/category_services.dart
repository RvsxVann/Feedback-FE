import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/category_model.dart';
import 'auth_services.dart';

class CategoryServices {
  final AuthServices _authService = AuthServices();

  Future<List<CategoryModel>> getCategories() async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.categories);
    final response = await http.get(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil kategori');
    }

    final List data = body['data'] ?? [];
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  Future<void> createCategory(String name) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.categories);
    final response = await http.post(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
      body: jsonEncode({'name': name}),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 201) {
      throw Exception(body['message'] ?? 'Gagal membuat kategori');
    }
  }

  Future<void> updateCategory(int id, String name) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}/$id');
    final response = await http.put(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
      body: jsonEncode({'name': name}),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal memperbarui kategori');
    }
  }

  Future<void> deleteCategory(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}/$id');
    final response = await http.delete(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal menonaktifkan kategori');
    }
  }

  Future<void> toggleCategory(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}/$id/toggle');
    final response = await http.patch(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengubah status kategori');
    }
  }
}

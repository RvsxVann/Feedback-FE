import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/category_model.dart';

class CategoryServices {
  Future<List<CategoryModel>> getCategories() async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.categories);

    final response = await http.get(url);

    if (response.statusCode == 200) {
      
      final List data = jsonDecode(response.body);

      return data.map((e) => CategoryModel.fromJson(e)).toList();
    } else {
      throw Exception("Gagal mengambil kategori");
    }
  }
}
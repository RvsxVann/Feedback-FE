import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/feedback_model.dart';
import 'auth_services.dart';

class FeedbackServices {
  final AuthServices _authService = AuthServices();

  Future<void> createFeedback(String message, int receiverId, int categoryId, {File? attachment}) async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.feedback);
    
    if (attachment != null) {
      // Use multipart form data for file upload
      final request = http.MultipartRequest('POST', url);
      
      final headers = await _authService.jsonHeaders(withAuth: true);
      request.headers.addAll(headers);
      
      request.fields['message'] = message;
      request.fields['receiverId'] = receiverId.toString();
      request.fields['categoryId'] = categoryId.toString();
      
      request.files.add(
        await http.MultipartFile.fromPath('file', attachment.path)
      );
      
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final body = jsonDecode(responseBody);
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(body['message'] ?? 'Gagal kirim feedback');
      }
    } else {
      // Use regular JSON for requests without files
      final response = await http.post(
        url,
        headers: await _authService.jsonHeaders(withAuth: true),
        body: jsonEncode({
          'message': message,
          'receiverId': receiverId,
          'categoryId': categoryId,
        }),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(body['message'] ?? 'Gagal kirim feedback');
      }
    }
  }

  Future<List<FeedbackModel>> getMyFeedback({bool sent = true, String? status}) async {
    final queryParameters = <String, String>{
      'type': sent ? 'sent' : 'received',
    };
    if (status != null) {
      queryParameters['status'] = status;
    }

    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.feedbackMe)
        .replace(queryParameters: queryParameters);

    final response = await http.get(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil feedback');
    }

    final List data = body['data'] ?? [];
    return data.map((e) => FeedbackModel.fromJson(e)).toList();
  }

  Future<void> approve(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.feedback}/$id/approve');
    final response = await http.patch(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal menyetujui feedback');
    }
  }

  Future<void> reject(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.feedback}/$id/reject');
    final response = await http.patch(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal menolak feedback');
    }
  }

  Future<List<FeedbackModel>> getAllFeedback({int page = 1, int limit = 10}) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.feedbackAll)
        .replace(queryParameters: queryParameters);
    final response = await http.get(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil semua feedback');
    }

    final List data = body['data']?['feedbacks'] ?? [];
    return data.map((e) => FeedbackModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getStats() async {
    final url = Uri.parse(ApiConfig.baseUrl + ApiConfig.feedbackStats);
    final response = await http.get(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil statistik feedback');
    }

    return Map<String, dynamic>.from(body['data'] ?? {});
  }

  Future<String> exportReport(String type) async {
    final path = type == 'excel'
        ? ApiConfig.feedbackExportExcel
        : ApiConfig.feedbackExportPdf;
    final url = Uri.parse(ApiConfig.baseUrl + path);
    final response = await http.get(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal mengekspor laporan');
    }

    return 'Laporan berhasil diunduh (${response.bodyBytes.length} bytes)';
  }

  Future<List<Map<String, dynamic>>> getTeachers() async {
    return await _authService.getAllUsers(role: 'teacher');
  }

  Future<FeedbackModel> getFeedbackDetail(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.feedback}/$id');
    final response = await http.get(
      url,
      headers: await _authService.jsonHeaders(withAuth: true),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil detail feedback');
    }

    final data = body['data'];
    return FeedbackModel.fromJson(data);
  }
}


import 'package:ukl_frontend/config/api_config.dart';

class FeedbackModel {
  final int id;
  final String text;
  final int categoryId;

  FeedbackModel({
    required this.id,
    required this.text,
    required this.categoryId
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'],
      text: json['text'],
      categoryId: json['category_id']
    );
  }
}
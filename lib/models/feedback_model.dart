class FeedbackModel {
  final int id;
  final String message;
  final int categoryId;
  final String status;
  final int senderId;
  final int receiverId;
  final String categoryName;
  final String senderName;
  final String receiverName;
  final String? attachment;

  FeedbackModel({
    required this.id,
    required this.message,
    required this.categoryId,
    required this.status,
    required this.senderId,
    required this.receiverId,
    required this.categoryName,
    required this.senderName,
    required this.receiverName,
    this.attachment,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'],
      message: json['message'] ?? '',
      categoryId: json['categoryId'] ?? 0,
      status: json['status'] ?? '',
      senderId: json['senderId'] ?? 0,
      receiverId: json['receiverId'] ?? 0,
      categoryName: json['category']?['name'] ?? '',
      senderName: json['sender']?['name'] ?? 'Unknown',
      receiverName: json['receiver']?['name'] ?? 'Unknown',
      attachment: json['attachment'],
    );
  }
}

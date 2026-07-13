class ApiConfig {
  // Set this to the backend address used by your frontend.
  // For local Windows/macOS/Linux builds, use localhost.
  // For Android emulator, use 10.0.2.2 instead of localhost.
  static const String baseUrl = "http://localhost:5000/api";

  static const String login = "/auth/login";
  static const String register = "/auth/register";
  static const String authMe = "/auth/me";
  static const String authUsers = "/auth/users";
  static const String teacherUsers = "/auth/users/teacher";

  static const String categories = "/categories";

  static const String feedback = "/feedback";
  static const String feedbackMe = "/feedback/me";
  static const String feedbackAll = "/feedback/all";
  static const String feedbackStats = "/feedback/stats";
  static const String feedbackExportPdf = "/feedback/export/pdf";
  static const String feedbackExportExcel = "/feedback/export/excel";
}
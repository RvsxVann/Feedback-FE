class ApiConfig {
  // Set this to the backend address used by your frontend.
  // For local Windows/macOS/Linux builds, use localhost.
  // For Android emulator, use 10.0.2.2 instead of localhost.
  static const String baseUrl = "http://localhost:5000/api";

  static const String login = "/auth/login";
  static const String register = "/auth/register";

  static const String categories = "/categories";
  static const String feedback = "/feedback";
}
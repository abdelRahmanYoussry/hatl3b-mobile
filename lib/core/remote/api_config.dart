/// All endpoints in one place, grouped by feature (same idea as drivethrough's AppConfig).
abstract class ApiConfig {
  // TODO: set the real backend URL once the backend is decided.
  static const String baseUrl = 'https://api.hatl3ab.example/api/v1/';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // ===================== Auth =====================
  static String profile() => 'auth/profile';

  // ===================== Categories =====================
  static String categories() => 'categories';
}

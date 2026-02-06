/// App constants
class AppConstants {
  static const String appName = 'Haritha Veedhi';
  static const String appVersion = '1.0.0';

  // API endpoints
  static const String baseUrl = 'https://api.example.com';
  static const String loginEndpoint = '/auth/login';
  static const String logoutEndpoint = '/auth/logout';
  static const String verifyOtpEndpoint = '/auth/verify-otp';

  // Timeout values
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Validation patterns
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\d{10}$';
}

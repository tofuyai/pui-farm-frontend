class ApiEndpoints {
  ApiEndpoints._();

  // Base URL - ganti dengan IP server Laravel kamu
  // Untuk emulator gunakan 10.0.2.2, untuk device gunakan IP komputer server
  static const String baseUrl = 'http://192.168.100.66:8000/api';
  // static const String baseUrl = 'http://192.168.100.50:8000/api';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String profile = '/auth/profile';
  static const String logout = '/auth/logout';
  static const String updateFcmToken = '/profile/fcm-token';

  // Admin endpoints
  static const String adminDashboard = '/admin/dashboard';
  static const String tasks = '/tasks';

  // Karyawan endpoints
  static const String karyawanDashboard = '/karyawan/dashboard';
  static const String productionRecords = '/production-records';
  static const String notifications = '/notifications';
}

class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const String login   = '/login';
  static const String logout  = '/logout';
  static const String user    = '/user';

  static const String eleves    = '/eleves';
  static const String bulletins = '/bulletins';
  static const String notes     = '/notes';
  static const String absences  = '/absences';
  static const String classes   = '/classes';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
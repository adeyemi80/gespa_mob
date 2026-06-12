cat > lib/features/auth/data/datasources/auth_remote_datasource.dart << 'EOF'
import 'package:dio/dio.dart';
import '../../../../core/api/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRemoteDatasource {
  final Dio _dio = DioClient.instance;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );

    final token = response.data['token'];
    final user  = response.data['user'];

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_role',  user['role'] ?? '');
    await prefs.setInt('user_id',       user['id']);

    return response.data;
  }

  Future<void> logout() async {
    await _dio.post(ApiConstants.logout);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<Map<String, dynamic>> getUser() async {
    final response = await _dio.get(ApiConstants.user);
    return response.data;
  }
}
EOF
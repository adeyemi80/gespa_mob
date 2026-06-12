import 'package:dio/dio.dart';
import '../../../../core/api/dio_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthRemoteDatasource {
  final Dio _dio = DioClient.instance;
  final _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final token = response.data['token'];
    final user  = response.data['user'];

    await _storage.write(key: 'auth_token',  value: token);
    await _storage.write(key: 'user_role',   value: user['role']   ?? '');
    await _storage.write(key: 'user_nom',    value: user['nom']    ?? '');
    await _storage.write(key: 'user_prenom', value: user['prenom'] ?? '');
    await _storage.write(key: 'user_id',     value: user['id'].toString());

    return response.data;
  }

  Future<void> logout() async {
    await _dio.post('/auth/logout');
    await _storage.deleteAll();
  }

  Future<Map<String, dynamic>> getUser() async {
    final response = await _dio.get('/auth/me');
    return response.data;
  }
}
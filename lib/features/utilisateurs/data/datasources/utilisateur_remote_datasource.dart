import 'package:dio/dio.dart';
import '../../../../core/api/dio_client.dart';

class UtilisateurRemoteDatasource {
  final Dio _dio = DioClient.instance;

  Future<Map<String, dynamic>> getUsers({
    int page = 1,
    String? role,
    String? search,
  }) async {
    final response = await _dio.get(
      '/users',
      queryParameters: {
        'page': page,
        if (role != null && role.isNotEmpty) 'role': role,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return response.data;
  }

  Future<void> createUser(Map<String, dynamic> data) async {
    await _dio.post('/users', data: data);
  }

  Future<void> updateUser(int id, Map<String, dynamic> data) async {
    await _dio.put('/users/$id', data: data);
  }

  Future<void> deleteUser(int id) async {
    await _dio.delete('/users/$id');
  }

  Future<void> resetPassword(int id, String password) async {
    await _dio.post('/users/$id/reset-password', data: {'password': password});
  }
}

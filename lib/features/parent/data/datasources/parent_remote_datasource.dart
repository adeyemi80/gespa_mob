import 'package:dio/dio.dart';
import '../../../../core/api/dio_client.dart';

class ParentRemoteDatasource {
  final Dio _dio = DioClient.instance;

  Future<Map<String, dynamic>> getDashboard({int trimestre = 1}) async {
    final response = await _dio.get(
      '/paren/dashboard',
      queryParameters: {'trimestre': trimestre},
    );
    return response.data;
  }
}

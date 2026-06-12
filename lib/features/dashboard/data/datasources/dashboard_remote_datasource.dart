import 'package:dio/dio.dart';
import '../../../../core/api/dio_client.dart';

class DashboardRemoteDatasource {
  final Dio _dio = DioClient.instance;

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _dio.get('/dashboard');
    return response.data;
  }
}
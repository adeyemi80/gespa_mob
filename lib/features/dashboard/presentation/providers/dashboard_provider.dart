import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';

final dashboardDatasourceProvider =
    Provider((_) => DashboardRemoteDatasource());

final dashboardProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final datasource = ref.read(dashboardDatasourceProvider);
  return datasource.getDashboard();
});
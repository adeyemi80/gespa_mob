import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/parent_remote_datasource.dart';

final parentDatasourceProvider =
    Provider((_) => ParentRemoteDatasource());

final trimestreParentProvider = StateProvider<int>((ref) => 1);

final parentDashboardProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final datasource = ref.read(parentDatasourceProvider);
  final trimestre  = ref.watch(trimestreParentProvider);
  return datasource.getDashboard(trimestre: trimestre);
});

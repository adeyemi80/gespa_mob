import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/utilisateur_remote_datasource.dart';
import '../../data/models/user_model.dart';

final utilisateurDatasourceProvider =
    Provider((_) => UtilisateurRemoteDatasource());

// Filtres
final userRoleFilterProvider    = StateProvider<String>((ref) => '');
final userSearchFilterProvider  = StateProvider<String>((ref) => '');
final userCurrentPageProvider   = StateProvider<int>((ref) => 1);

// Liste paginée
final utilisateursProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final datasource = ref.read(utilisateurDatasourceProvider);
  final role       = ref.watch(userRoleFilterProvider);
  final search     = ref.watch(userSearchFilterProvider);
  final page       = ref.watch(userCurrentPageProvider);

  return datasource.getUsers(page: page, role: role, search: search);
});
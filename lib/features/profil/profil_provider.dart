import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/paren.dart';
import '../../core/network/api_service.dart';

class ProfilState {
  final Paren?  profil;
  final bool    loading;
  final String? error;

  const ProfilState({
    this.profil,
    this.loading = false,
    this.error,
  });

  ProfilState copyWith({
    Paren?  profil,
    bool?   loading,
    String? error,
  }) {
    return ProfilState(
      profil:  profil  ?? this.profil,
      loading: loading ?? this.loading,
      error:   error,
    );
  }
}

class ProfilNotifier extends StateNotifier<ProfilState> {
  final ApiService _api;
  final Box        _box = Hive.box('profil');

  ProfilNotifier(this._api) : super(const ProfilState());

  Future<void> loadProfil(int parenId) async {
    state = state.copyWith(loading: true);

    final cached = _box.get('paren_$parenId');
    if (cached != null) {
      state = state.copyWith(
        profil:  Paren.fromJson(Map<String, dynamic>.from(cached)),
        loading: false,
      );
    }

    try {
      final response = await _api.client.get('/parens/$parenId');
      final profil   = Paren.fromJson(response.data);

      _box.put('paren_$parenId', profil.toJson());

      state = state.copyWith(profil: profil, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> updateProfil(
      int parenId, Map<String, dynamic> data) async {
    state = state.copyWith(loading: true);
    try {
      final response =
          await _api.client.put('/parens/$parenId', data: data);
      final profil = Paren.fromJson(response.data);

      _box.put('paren_$parenId', profil.toJson());

      state = state.copyWith(profil: profil, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final profilProvider =
    StateNotifierProvider<ProfilNotifier, ProfilState>((ref) {
  return ProfilNotifier(ref.watch(apiServiceProvider));
});
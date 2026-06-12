import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bulletin.dart';
import '../../core/network/api_service.dart';

class BulletinState {
  final List<Bulletin> bulletins;
  final bool           loading;
  final String?        error;

  const BulletinState({
    this.bulletins = const [],
    this.loading   = false,
    this.error,
  });

  BulletinState copyWith({
    List<Bulletin>? bulletins,
    bool?           loading,
    String?         error,
  }) {
    return BulletinState(
      bulletins: bulletins ?? this.bulletins,
      loading:   loading   ?? this.loading,
      error:     error,
    );
  }
}

class BulletinNotifier extends StateNotifier<BulletinState> {
  final ApiService _api;
  final Box        _box = Hive.box('bulletins');

  BulletinNotifier(this._api) : super(const BulletinState());

  Future<void> loadBulletins(int eleveId) async {
    state = state.copyWith(loading: true);

    final cached = _box.get('eleve_$eleveId');
    if (cached != null) {
      final list = (cached as List)
          .map((e) => Bulletin.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      state = state.copyWith(bulletins: list, loading: false);
    }

    try {
      final response =
          await _api.client.get('/eleves/$eleveId/bulletins');
      final list = (response.data as List)
          .map((e) => Bulletin.fromJson(e))
          .toList();

      _box.put('eleve_$eleveId', list.map((e) => e.toJson()).toList());

      state = state.copyWith(bulletins: list, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final bulletinProvider =
    StateNotifierProvider<BulletinNotifier, BulletinState>((ref) {
  return BulletinNotifier(ref.watch(apiServiceProvider));
});
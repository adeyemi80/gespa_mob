import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/enfant.dart';
import '../../core/network/api_service.dart';

/*
|--------------------------------------------------------------------------
| STATE
|--------------------------------------------------------------------------
*/
class EnfantState {
  final List<Enfant> enfants;
  final Enfant?      selected;
  final bool         loading;
  final String?      error;

  const EnfantState({
    this.enfants  = const [],
    this.selected,
    this.loading  = false,
    this.error,
  });

  EnfantState copyWith({
    List<Enfant>? enfants,
    Enfant?       selected,
    bool?         loading,
    String?       error,
  }) {
    return EnfantState(
      enfants:  enfants  ?? this.enfants,
      selected: selected ?? this.selected,
      loading:  loading  ?? this.loading,
      error:    error,
    );
  }
}

/*
|--------------------------------------------------------------------------
| NOTIFIER
|--------------------------------------------------------------------------
*/
class EnfantNotifier extends StateNotifier<EnfantState> {
  final ApiService _api;
  final Box        _box = Hive.box('enfants');

  EnfantNotifier(this._api) : super(const EnfantState());

  Future<void> loadEnfants(int parenId) async {
    state = state.copyWith(loading: true);

    // Charger depuis le cache Hive d'abord
    final cached = _box.get('paren_$parenId');
    if (cached != null) {
      final list = (cached as List)
          .map((e) => Enfant.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      state = state.copyWith(
        enfants:  list,
        selected: list.isNotEmpty ? list.first : null,
        loading:  false,
      );
    }

    // Puis rafraîchir depuis l'API
    try {
      final response = await _api.client.get('/parens/$parenId/enfants');
      final list = (response.data as List)
          .map((e) => Enfant.fromJson(e))
          .toList();

      // Mettre à jour le cache
      _box.put('paren_$parenId',
          list.map((e) => e.toJson()).toList());

      state = state.copyWith(
        enfants:  list,
        selected: list.isNotEmpty ? list.first : null,
        loading:  false,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  void selectEnfant(Enfant enfant) {
    state = state.copyWith(selected: enfant);
  }
}

/*
|--------------------------------------------------------------------------
| PROVIDER
|--------------------------------------------------------------------------
*/
final enfantProvider =
    StateNotifierProvider<EnfantNotifier, EnfantState>((ref) {
  return EnfantNotifier(ref.watch(apiServiceProvider));
});
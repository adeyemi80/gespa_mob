import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/paiement.dart';
import '../../core/network/api_service.dart';

class PaiementState {
  final List<Paiement> paiements;
  final bool           loading;
  final String?        error;

  const PaiementState({
    this.paiements = const [],
    this.loading   = false,
    this.error,
  });

  PaiementState copyWith({
    List<Paiement>? paiements,
    bool?           loading,
    String?         error,
  }) {
    return PaiementState(
      paiements: paiements ?? this.paiements,
      loading:   loading   ?? this.loading,
      error:     error,
    );
  }

  double get totalVerse =>
      paiements.fold(0, (s, p) => s + p.montantVerse);

  double get totalRestant =>
      paiements.fold(0, (s, p) => s + (p.resteAPayer ?? 0));
}

class PaiementNotifier extends StateNotifier<PaiementState> {
  final ApiService _api;
  final Box        _box = Hive.box('paiements');

  PaiementNotifier(this._api) : super(const PaiementState());

  Future<void> loadPaiements(int eleveId) async {
    state = state.copyWith(loading: true);

    final cached = _box.get('eleve_$eleveId');
    if (cached != null) {
      final list = (cached as List)
          .map((e) => Paiement.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      state = state.copyWith(paiements: list, loading: false);
    }

    try {
      final response =
          await _api.client.get('/eleves/$eleveId/paiements');
      final list = (response.data as List)
          .map((e) => Paiement.fromJson(e))
          .toList();

      _box.put('eleve_$eleveId', list.map((e) => e.toJson()).toList());

      state = state.copyWith(paiements: list, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final paiementProvider =
    StateNotifierProvider<PaiementNotifier, PaiementState>((ref) {
  return PaiementNotifier(ref.watch(apiServiceProvider));
});
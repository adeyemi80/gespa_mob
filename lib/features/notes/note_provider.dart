import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/note.dart';
import '../../core/network/api_service.dart';

class NoteState {
  final List<Note> notes;
  final bool       loading;
  final String?    error;

  const NoteState({
    this.notes   = const [],
    this.loading = false,
    this.error,
  });

  NoteState copyWith({
    List<Note>? notes,
    bool?       loading,
    String?     error,
  }) {
    return NoteState(
      notes:   notes   ?? this.notes,
      loading: loading ?? this.loading,
      error:   error,
    );
  }

  /*
  |--------------------------------------------------------------------------
  | GROUPER PAR TRIMESTRE
  |--------------------------------------------------------------------------
  */
  Map<String, List<Note>> get byTrimestre {
    final map = <String, List<Note>>{};
    for (final note in notes) {
      final key = note.trimestreNom ?? 'Trimestre ${note.trimestreId}';
      map.putIfAbsent(key, () => []).add(note);
    }
    return map;
  }

  /*
  |--------------------------------------------------------------------------
  | GROUPER PAR MATIERE
  |--------------------------------------------------------------------------
  */
  Map<String, List<Note>> get byMatiere {
    final map = <String, List<Note>>{};
    for (final note in notes) {
      final key = note.matiereNom ?? 'Matière ${note.matiereId}';
      map.putIfAbsent(key, () => []).add(note);
    }
    return map;
  }

  /*
  |--------------------------------------------------------------------------
  | MOYENNE GENERALE
  |--------------------------------------------------------------------------
  */
  double? get moyenneGenerale {
    final valides = notes.where((n) => n.moyenneMatiere != null).toList();
    if (valides.isEmpty) return null;
    return valides.fold<double>(0, (s, n) => s + n.moyenneMatiere!) /
        valides.length;
  }
}

class NoteNotifier extends StateNotifier<NoteState> {
  final ApiService _api;
  final Box        _box = Hive.box('notes');

  NoteNotifier(this._api) : super(const NoteState());

  Future<void> loadNotes(int inscriptionId) async {
    state = state.copyWith(loading: true);

    // Cache
    final cached = _box.get('inscription_$inscriptionId');
    if (cached != null) {
      final list = (cached as List)
          .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      state = state.copyWith(notes: list, loading: false);
    }

    // API
    try {
      final response = await _api.client
          .get('/inscriptions/$inscriptionId/notes');
      final list = (response.data as List)
          .map((e) => Note.fromJson(e))
          .toList();

      _box.put('inscription_$inscriptionId',
          list.map((e) => e.toJson()).toList());

      state = state.copyWith(notes: list, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final noteProvider =
    StateNotifierProvider<NoteNotifier, NoteState>((ref) {
  return NoteNotifier(ref.watch(apiServiceProvider));
});
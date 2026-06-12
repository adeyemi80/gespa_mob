import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/note_service.dart';

class NoteProvider extends ChangeNotifier {
  List<Note> _notes   = [];
  bool       _loading = false;
  String?    _error;

  List<Note> get notes   => _notes;
  bool       get loading => _loading;
  String?    get error   => _error;

  /*
  |--------------------------------------------------------------------------
  | NOTES PAR INSCRIPTION
  |--------------------------------------------------------------------------
  */
  Future<void> loadNotes(int inscriptionId) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _notes = await NoteService.getNotesByInscription(inscriptionId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /*
  |--------------------------------------------------------------------------
  | NOTES PAR TRIMESTRE
  |--------------------------------------------------------------------------
  */
  Future<void> loadNotesByTrimestre({
    required int inscriptionId,
    required int trimestreId,
  }) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _notes = await NoteService.getNotesByTrimestre(
        inscriptionId: inscriptionId,
        trimestreId:   trimestreId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /*
  |--------------------------------------------------------------------------
  | GROUPER PAR TRIMESTRE (pour affichage)
  |--------------------------------------------------------------------------
  */
  Map<String, List<Note>> get notesByTrimestre {
    final Map<String, List<Note>> map = {};
    for (final note in _notes) {
      final key = note.trimestreNom ?? 'Trimestre ${note.trimestreId}';
      map.putIfAbsent(key, () => []).add(note);
    }
    return map;
  }

  /*
  |--------------------------------------------------------------------------
  | GROUPER PAR MATIERE (pour affichage)
  |--------------------------------------------------------------------------
  */
  Map<String, List<Note>> get notesByMatiere {
    final Map<String, List<Note>> map = {};
    for (final note in _notes) {
      final key = note.matiereNom ?? 'Matière ${note.matiereId}';
      map.putIfAbsent(key, () => []).add(note);
    }
    return map;
  }

  /*
  |--------------------------------------------------------------------------
  | MOYENNE GENERALE (toutes matieres confondues)
  |--------------------------------------------------------------------------
  */
  double? get moyenneGenerale {
    final valides = _notes
        .where((n) => n.moyenneMatiere != null)
        .toList();
    if (valides.isEmpty) return null;
    final total = valides.fold<double>(
        0, (sum, n) => sum + n.moyenneMatiere!);
    return total / valides.length;
  }
}
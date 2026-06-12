import 'package:flutter/material.dart';
import '../models/enfant.dart';
import '../services/enfant_service.dart';

class EnfantProvider extends ChangeNotifier {
  List<Enfant> _enfants = [];
  Enfant?      _selected;
  bool         _loading = false;
  String?      _error;

  List<Enfant> get enfants  => _enfants;
  Enfant?      get selected => _selected;
  bool         get loading  => _loading;
  String?      get error    => _error;

  /*
  |--------------------------------------------------------------------------
  | CHARGER MES ENFANTS
  |--------------------------------------------------------------------------
  */
  Future<void> loadEnfants(int parenId) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _enfants = await EnfantService.getMesEnfants(parenId);
      if (_enfants.isNotEmpty) _selected = _enfants.first;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /*
  |--------------------------------------------------------------------------
  | CHANGER L'ENFANT SELECTIONNE
  |--------------------------------------------------------------------------
  */
  void selectEnfant(Enfant enfant) {
    _selected = enfant;
    notifyListeners();
  }
}
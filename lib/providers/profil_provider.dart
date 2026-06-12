import 'package:flutter/material.dart';
import '../models/paren.dart';
import '../services/profil_service.dart';

class ProfilProvider extends ChangeNotifier {
  Paren?  _profil;
  bool    _loading = false;
  String? _error;

  Paren?  get profil  => _profil;
  bool    get loading => _loading;
  String? get error   => _error;

  Future<void> loadProfil(int parenId) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _profil = await ProfilService.getProfil(parenId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfil(
      int parenId, Map<String, dynamic> data) async {
    _loading = true;
    notifyListeners();

    try {
      _profil = await ProfilService.updateProfil(parenId, data);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
import 'package:flutter/material.dart';
import '../models/paiement.dart';
import '../services/paiement_service.dart';

class PaiementProvider extends ChangeNotifier {
  List<Paiement> _paiements = [];
  bool           _loading   = false;
  String?        _error;

  List<Paiement> get paiements => _paiements;
  bool           get loading   => _loading;
  String?        get error     => _error;

  double get totalVerse =>
      _paiements.fold(0, (sum, p) => sum + p.montantVerse);

  double? get totalRestant {
    final valides = _paiements.where((p) => p.resteAPayer != null).toList();
    if (valides.isEmpty) return null;
    return valides.fold(0, (sum, p) => sum + p.resteAPayer!);
  }

  Future<void> loadPaiements(int eleveId) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _paiements = await PaiementService.getPaiementsByEleve(eleveId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
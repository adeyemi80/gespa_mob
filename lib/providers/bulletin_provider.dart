import 'package:flutter/material.dart';
import '../models/bulletin.dart';
import '../services/bulletin_service.dart';

class BulletinProvider extends ChangeNotifier {
  List<Bulletin> _bulletins = [];
  bool           _loading   = false;
  String?        _error;

  List<Bulletin> get bulletins => _bulletins;
  bool           get loading   => _loading;
  String?        get error     => _error;

  Future<void> loadBulletins(int eleveId) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _bulletins = await BulletinService.getBulletinsByEleve(eleveId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
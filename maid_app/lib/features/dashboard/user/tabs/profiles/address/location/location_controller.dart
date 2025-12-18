import 'package:flutter/foundation.dart';
import 'location_services.dart';

class LocationController extends ChangeNotifier {
  bool _loading = false;
  String? _error;

  List<Map<String, dynamic>> _provinces = [];
  List<Map<String, dynamic>> _dristics = [];
  List<Map<String, dynamic>> _villages = [];

  bool get loading => _loading;
  String? get error => _error;

  List<Map<String, dynamic>> get provinces => _provinces;
  List<Map<String, dynamic>> get dristics => _dristics;
  List<Map<String, dynamic>> get villages => _villages;

 

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  /// =========================
  /// LOAD PROVINCES
  /// =========================
  Future<void> loadProvinces() async {
  try {
    _error = null;
    _provinces = await LocationService.getProvinces();
    _dristics = [];
    _villages = [];
    notifyListeners();
  } catch (e) {
    _setError(e.toString());
  }
}

  /// =========================
  /// LOAD DRISTICS BY PROVINCE
  /// =========================
  Future<void> loadDristics(int provinceId) async {
  try {
    _error = null;
    _dristics = await LocationService.getDristics(provinceId);
    _villages = [];
    notifyListeners();
  } catch (e) {
    _setError(e.toString());
  }
}

  /// =========================
  /// LOAD VILLAGES BY DRISTIC
  /// =========================
  Future<void> loadVillages(int dristicId) async {
  try {
    _error = null;
    _villages = await LocationService.getVillages(dristicId);
    notifyListeners();
  } catch (e) {
    _setError(e.toString());
  }
}

  /// =========================
  /// RESET (เวลาออกจากหน้า)
  /// =========================
  void clear() {
    _provinces = [];
    _dristics = [];
    _villages = [];
    _error = null;
    _loading = false;
    notifyListeners();
  }
}
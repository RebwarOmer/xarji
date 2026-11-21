import 'package:flutter/foundation.dart';
import '../services/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  String _displayName = 'User';
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Always non-null single local profile (id: 1); name is purely a display label.
  Map<String, dynamic>? get currentUser => {'id': 1, 'name': _displayName};
  String get displayName => _displayName;
  bool get isLoading => false;
  bool get isAuthenticated => true;

  Future<void> init() async {
    _displayName = await _dbHelper.getDisplayName();
    notifyListeners();
  }

  Future<bool> updateProfileName(String newName) async {
    final clean = newName.trim();
    if (clean.isEmpty) return false;
    _displayName = clean;
    await _dbHelper.setAppSetting('display_name', clean);
    notifyListeners();
    return true;
  }
}

import 'package:flutter/foundation.dart';
import '../services/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _currentUser = await _dbHelper.getOrCreateDefaultUser();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register(String name, String password) async {
    _isLoading = true;
    notifyListeners();

    final user = await _dbHelper.createUser(name, password);
    _isLoading = false;

    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> login(String name, String password) async {
    _isLoading = true;
    notifyListeners();

    final user = await _dbHelper.loginUser(name, password);
    _isLoading = false;

    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> updateProfileName(String newName) async {
    if (_currentUser == null) return false;
    final userId = _currentUser!['id'] as int;
    final result = await _dbHelper.updateUserProfile(userId, newName);
    if (result > 0) {
      _currentUser = Map<String, dynamic>.from(_currentUser!)
        ..['name'] = newName;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (_currentUser == null) return false;
    final userId = _currentUser!['id'] as int;
    final result = await _dbHelper.updateUserPassword(
      userId,
      currentPassword,
      newPassword,
    );
    if (result > 0) {
      _currentUser = Map<String, dynamic>.from(_currentUser!)
        ..['password'] = newPassword;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}

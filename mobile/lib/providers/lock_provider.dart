import 'package:flutter/foundation.dart';
import '../services/database_helper.dart';

class LockProvider extends ChangeNotifier {
  bool _lockEnabled = false;
  bool _locked = true;
  String _savedPasscode = "";

  bool get lockEnabled => _lockEnabled;
  bool get locked => _locked;

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Initialize and check passcode status
  Future<void> init(int userId) async {
    final lockData = await _dbHelper.getIncomeLock(userId);
    if (lockData != null) {
      _lockEnabled = true;
      _savedPasscode = lockData['passcode'] as String;
      // Default to locked if lock is enabled
      _locked = lockData['is_locked'] == 1;
    } else {
      _lockEnabled = false;
      _locked = false;
      _savedPasscode = "";
    }
    notifyListeners();
  }

  // Set the passcode lock
  Future<bool> setLock(int userId, String passcode) async {
    final successCount = await _dbHelper.setIncomeLock(userId, passcode, 1);
    if (successCount > 0) {
      _lockEnabled = true;
      _locked = true;
      _savedPasscode = passcode;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Verify and unlock
  bool verifyAndUnlock(String passcode) {
    if (!_lockEnabled) return true;
    if (passcode == _savedPasscode) {
      _locked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Change lock passcode
  Future<bool> changeLock(
    int userId,
    String currentPasscode,
    String newPasscode,
  ) async {
    if (!_lockEnabled || currentPasscode != _savedPasscode) return false;
    final successCount = await _dbHelper.setIncomeLock(userId, newPasscode, 1);
    if (successCount > 0) {
      _savedPasscode = newPasscode;
      _locked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Disable lock passcode
  Future<bool> disableLock(int userId, String currentPasscode) async {
    if (!_lockEnabled || currentPasscode != _savedPasscode) return false;
    final successCount = await _dbHelper.removeIncomeLock(userId);
    if (successCount > 0) {
      _lockEnabled = false;
      _locked = false;
      _savedPasscode = "";
      notifyListeners();
      return true;
    }
    return false;
  }

  // Force lock (e.g. when app goes to background or user logs out)
  void lock() {
    if (_lockEnabled) {
      _locked = true;
      notifyListeners();
    }
  }
}

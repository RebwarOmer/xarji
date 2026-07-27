import 'package:flutter/foundation.dart';
import '../services/database_helper.dart';
import 'transaction_provider.dart';

class DebtProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _debts = [];
  Map<String, dynamic> _summary = {
    'totalDebt': 0.0,
    'totalFinance': 0.0,
    'totalRemaining': 0.0,
    'upcomingCount': 0,
  };
  bool _isLoading = false;

  List<Map<String, dynamic>> get debts => _debts;
  Map<String, dynamic> get summary => _summary;
  bool get isLoading => _isLoading;

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> fetchDebts(int userId, {String? type}) async {
    try {
      _debts = await _dbHelper.getDebts(userId, type: type);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print("Error fetching debts: $e");
    }
  }

  Future<void> fetchSummary(int userId) async {
    try {
      _summary = await _dbHelper.getDebtSummary(userId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print("Error fetching debt summary: $e");
    }
  }

  Future<void> fetchAll(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await Future.wait([fetchDebts(userId), fetchSummary(userId)]);
    } catch (e) {
      if (kDebugMode) print("Error fetching all debt data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addDebt(int userId, Map<String, dynamic> data) async {
    data['user_id'] = userId;
    final id = await _dbHelper.insertDebt(data);
    if (id > 0) {
      await fetchAll(userId);
      return true;
    }
    return false;
  }

  Future<bool> updateDebt(int userId, Map<String, dynamic> data) async {
    final count = await _dbHelper.updateDebt(data);
    if (count > 0) {
      await fetchAll(userId);
      return true;
    }
    return false;
  }

  Future<bool> deleteDebt(int userId, int debtId) async {
    final count = await _dbHelper.deleteDebt(debtId);
    if (count > 0) {
      await fetchAll(userId);
      return true;
    }
    return false;
  }

  Future<bool> logPayment({
    required int userId,
    required int debtId,
    required double amount,
    required String paidOn,
    String? nextDueDate,
    required TransactionProvider txProvider,
  }) async {
    final success = await _dbHelper.logDebtPayment(
      debtId,
      amount,
      paidOn,
      nextDueDate: nextDueDate,
    );

    if (success) {
      // 1. Refresh debt list and summary
      await fetchAll(userId);

      // 2. Invalidate & refresh transaction provider expense cache/totals
      await txProvider.fetchTotals(userId);
      await txProvider.fetchExpenses(userId);
      await txProvider.fetchLogPage(userId, offset: 0);

      return true;
    }
    return false;
  }
}

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import '../services/database_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _expenses = [];
  List<Map<String, dynamic>> _income = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;

  // Cached aggregate metrics
  double _cachedTotalExpenses = 0.0;
  double _cachedTotalIncome = 0.0;
  bool _incomeLocked = false;

  // Paginated Log State
  List<Map<String, dynamic>> _logEntries = [];
  bool _hasMoreLogEntries = true;
  bool _isLogLoading = false;
  int _dataVersion = 0;

  int get dataVersion => _dataVersion;
  void notifyDataChanged() {
    _dataVersion++;
    notifyListeners();
  }

  List<Map<String, dynamic>> get expenses => _expenses;
  List<Map<String, dynamic>> get income {
    if (_incomeLocked) return [];
    return _income;
  }

  double get todayExpenseTotal {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _expenses
        .where((e) => e['spent_on'] == todayStr)
        .fold(0.0, (sum, item) => sum + (item['amount'] as num).toDouble());
  }

  double get todayIncomeTotal {
    if (_incomeLocked) return 0.0;
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _income
        .where((i) => i['received_on'] == todayStr)
        .fold(0.0, (sum, item) => sum + (item['amount'] as num).toDouble());
  }

  List<Map<String, dynamic>> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get incomeLocked => _incomeLocked;

  List<Map<String, dynamic>> get logEntries => _logEntries;
  bool get hasMoreLogEntries => _hasMoreLogEntries;
  bool get isLogLoading => _isLogLoading;

  double get totalExpenses => _cachedTotalExpenses;
  double get totalIncome {
    if (_incomeLocked) return 0.0;
    return _cachedTotalIncome;
  }

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  void setIncomeLocked(bool locked, int userId) {
    if (_incomeLocked != locked) {
      _incomeLocked = locked;
      fetchTotals(userId).then((_) => notifyListeners());
    }
  }

  // SQL-aggregated totals fetch
  Future<void> fetchTotals(int userId) async {
    try {
      final totals = await _dbHelper.getDashboardTotals(
        userId,
        includeIncome: !_incomeLocked,
      );
      _cachedTotalExpenses = totals['totalExpenses'] ?? 0.0;
      _cachedTotalIncome = _incomeLocked ? 0.0 : (totals['totalIncome'] ?? 0.0);
    } catch (e) {
      if (kDebugMode) print("Error fetching totals: $e");
    }
  }

  // Boot fetch: load categories, expenses, income, log page, & totals
  Future<void> fetchAll(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _dbHelper.getCategories(userId);
      await fetchExpenses(userId);
      if (!_incomeLocked) {
        await fetchIncome(userId);
      }
      await fetchTotals(userId);
      await fetchLogPage(userId, offset: 0);
      _dataVersion++;
    } catch (e) {
      if (kDebugMode) print("Error fetching boot data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // On-demand fetch for Expenses tab
  Future<void> fetchExpenses(int userId) async {
    try {
      _expenses = await _dbHelper.getExpenses(userId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print("Error fetching expenses: $e");
    }
  }

  // On-demand fetch for Income tab
  Future<void> fetchIncome(int userId) async {
    if (_incomeLocked) return;
    try {
      _income = await _dbHelper.getIncome(userId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print("Error fetching income: $e");
    }
  }

  // --- PAGINATED LOG FETCHING ---
  Future<void> fetchLogPage(
    int userId, {
    required int offset,
    int limit = 30,
    String? search,
    String? category,
    String? startDate,
    String? endDate,
  }) async {
    _isLogLoading = true;
    notifyListeners();

    try {
      final results = await _dbHelper.getLogEntriesPaginated(
        userId,
        limit: limit,
        offset: offset,
        search: search,
        category: category,
        startDate: startDate,
        endDate: endDate,
      );

      if (offset == 0) {
        _logEntries = results;
      } else {
        _logEntries = [..._logEntries, ...results];
      }

      _hasMoreLogEntries = results.length == limit;
    } catch (e) {
      if (kDebugMode) print("Error fetching log entries: $e");
    } finally {
      _isLogLoading = false;
      notifyListeners();
    }
  }

  // --- EXPENSE ACTIONS (Instant UI Update + Background Re-sync) ---
  Future<bool> addExpense({
    required int userId,
    required String itemName,
    required double amount,
    required String category,
    required String note,
    required String spentOn,
  }) async {
    final row = {
      'user_id': userId,
      'item_name': itemName,
      'amount': amount,
      'category': category,
      'note': note,
      'spent_on': spentOn,
    };
    final id = await _dbHelper.insertExpense(row);
    if (id > 0) {
      final newEntry = {'id': id, ...row};
      _expenses = [newEntry, ..._expenses];
      _cachedTotalExpenses += amount;
      _dataVersion++;
      notifyListeners();

      fetchTotals(userId);
      fetchExpenses(userId);
      if (_logEntries.isNotEmpty) {
        fetchLogPage(userId, offset: 0);
      }
      return true;
    }
    return false;
  }

  Future<bool> updateExpense({
    required int id,
    required int userId,
    required String itemName,
    required double amount,
    required String category,
    required String note,
    required String spentOn,
  }) async {
    final row = {
      'id': id,
      'user_id': userId,
      'item_name': itemName,
      'amount': amount,
      'category': category,
      'note': note,
      'spent_on': spentOn,
    };
    final count = await _dbHelper.updateExpense(row);
    if (count > 0) {
      final index = _expenses.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _expenses = List.from(_expenses)..[index] = row;
        _dataVersion++;
        notifyListeners();
      }
      fetchTotals(userId);
      fetchExpenses(userId);
      if (_logEntries.isNotEmpty) {
        fetchLogPage(userId, offset: 0);
      }
      return true;
    }
    return false;
  }

  Future<bool> deleteExpense(int id, int userId) async {
    final count = await _dbHelper.deleteExpense(id);
    if (count > 0) {
      _expenses = _expenses.where((e) => e['id'] != id).toList();
      _dataVersion++;
      notifyListeners();

      fetchTotals(userId);
      fetchExpenses(userId);
      if (_logEntries.isNotEmpty) {
        fetchLogPage(userId, offset: 0);
      }
      return true;
    }
    return false;
  }

  // --- INCOME ACTIONS (Instant UI Update + Background Re-sync) ---
  Future<bool> addIncome({
    required int userId,
    required String source,
    required double amount,
    required String note,
    required String receivedOn,
  }) async {
    final row = {
      'user_id': userId,
      'source': source,
      'amount': amount,
      'note': note,
      'received_on': receivedOn,
    };
    final id = await _dbHelper.insertIncome(row);
    if (id > 0) {
      final newEntry = {'id': id, ...row};
      _income = [newEntry, ..._income];
      _cachedTotalIncome += amount;
      _dataVersion++;
      notifyListeners();

      fetchTotals(userId);
      fetchIncome(userId);
      if (_logEntries.isNotEmpty) {
        fetchLogPage(userId, offset: 0);
      }
      return true;
    }
    return false;
  }

  Future<bool> updateIncome({
    required int id,
    required int userId,
    required String source,
    required double amount,
    required String note,
    required String receivedOn,
  }) async {
    final row = {
      'id': id,
      'user_id': userId,
      'source': source,
      'amount': amount,
      'note': note,
      'received_on': receivedOn,
    };
    final count = await _dbHelper.updateIncome(row);
    if (count > 0) {
      final index = _income.indexWhere((i) => i['id'] == id);
      if (index != -1) {
        _income = List.from(_income)..[index] = row;
        _dataVersion++;
        notifyListeners();
      }
      fetchTotals(userId);
      fetchIncome(userId);
      if (_logEntries.isNotEmpty) {
        fetchLogPage(userId, offset: 0);
      }
      return true;
    }
    return false;
  }

  Future<bool> deleteIncome(int id, int userId) async {
    final count = await _dbHelper.deleteIncome(id);
    if (count > 0) {
      _income = _income.where((i) => i['id'] != id).toList();
      _dataVersion++;
      notifyListeners();

      fetchTotals(userId);
      fetchIncome(userId);
      if (_logEntries.isNotEmpty) {
        fetchLogPage(userId, offset: 0);
      }
      return true;
    }
    return false;
  }

  // --- SQL-BACKED ANALYTICS METHODS ---

  Future<double> getTodayExpenseTotal(int userId) async {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final totals = await _dbHelper.getDailyExpenseTotals(
      userId,
      todayStr,
      todayStr,
    );
    if (totals.isEmpty) return 0.0;
    return (totals.first['total'] as num).toDouble();
  }

  Future<Map<String, dynamic>> getSummary(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    final dailyTotals = await _dbHelper.getDailyExpenseTotals(
      userId,
      startStr,
      endStr,
    );
    final total = dailyTotals.fold(
      0.0,
      (sum, item) => sum + (item['total'] as num).toDouble(),
    );
    final activeDays =
        dailyTotals
            .where((item) => (item['total'] as num).toDouble() > 0)
            .length;

    final catTotals = await _dbHelper.getCategoryTotals(
      userId,
      startStr,
      endStr,
    );
    final count = catTotals.fold(0, (sum, item) => sum + 1);

    final daysInPeriod = max(1, end.difference(start).inDays + 1);
    final dailyAverage = total / daysInPeriod;

    return {
      'total': total,
      'count': count,
      'daily_average': dailyAverage,
      'active_days': activeDays,
    };
  }

  Future<List<Map<String, dynamic>>> getDailySpendingBars(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    final dailyRows = await _dbHelper.getDailyExpenseTotals(
      userId,
      startStr,
      endStr,
    );
    final Map<String, double> dayTotalsMap = {
      for (final row in dailyRows)
        (row['spent_on'] as String): (row['total'] as num).toDouble(),
    };

    final daysCount = max(1, end.difference(start).inDays + 1);
    List<Map<String, dynamic>> bars = [];

    double maxAmount = dayTotalsMap.values.fold(0.0, max);
    if (maxAmount == 0) maxAmount = 1.0;

    final widthPerBar = max(8.0, 260.0 / daysCount);
    final spacing = max(
      4.0,
      (280.0 - (widthPerBar * daysCount)) / max(1, daysCount - 1),
    );

    for (var i = 0; i < daysCount; i++) {
      final parsedDate = start.add(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(parsedDate);
      final amount = dayTotalsMap[dateStr] ?? 0.0;

      final label =
          daysCount <= 7
              ? DateFormat('E').format(parsedDate)
              : DateFormat('d/M').format(parsedDate);

      const double barMaxHeight = 110.0;
      final height = (amount / maxAmount) * barMaxHeight;

      bars.add({
        'label': label,
        'amount': amount,
        'height': height,
        'width': widthPerBar - 2.0,
        'x': 15.0 + i * (widthPerBar + spacing),
      });
    }

    return bars;
  }

  Future<List<Map<String, dynamic>>> getDonutSlices(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    final catRows = await _dbHelper.getCategoryTotals(userId, startStr, endStr);
    if (catRows.isEmpty) return [];

    final total = catRows.fold(
      0.0,
      (sum, item) => sum + (item['total'] as num).toDouble(),
    );
    if (total == 0.0) return [];

    final colors = {
      'food_drinks': '#38bdf8',
      'transportation': '#f59e0b',
      'housing': '#ec4899',
      'bills_utilities': '#8b5cf6',
      'entertainment': '#10b981',
      'shopping': '#f43f5e',
      'health': '#ef4444',
      'education': '#06b6d4',
      'travel': '#14b8a6',
      'work': '#6366f1',
      'gifts': '#eab308',
      'other': '#64748b',
    };

    final List<Map<String, dynamic>> slices = [];
    for (final row in catRows) {
      final cat = row['category'] as String;
      final amt = (row['total'] as num).toDouble();
      final percent = ((amt / total) * 100).round();

      slices.add({
        'label': formatCategoryName(cat),
        'category': cat,
        'total': amt,
        'percent': percent,
        'color': colors[cat] ?? '#64748b',
      });
    }

    slices.sort(
      (a, b) => (b['total'] as double).compareTo(a['total'] as double),
    );
    return slices;
  }

  Future<List<Map<String, dynamic>>> getTopItems(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    if (kIsWeb) return [];
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      'SELECT item_name AS name, COUNT(*) AS count, SUM(amount) AS total FROM expenses WHERE user_id = ? AND spent_on >= ? AND spent_on <= ? GROUP BY item_name ORDER BY total DESC LIMIT 5',
      [userId, startStr, endStr],
    );
    return rows
        .map(
          (r) => {
            'name': r['name'] as String,
            'count': r['count'] as int,
            'total': (r['total'] as num).toDouble(),
          },
        )
        .toList();
  }

  Future<Map<String, dynamic>> getInsights(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    if (kIsWeb) return {};
    final db = await _dbHelper.database;

    final largestRows = await db.rawQuery(
      'SELECT item_name AS item, amount, spent_on AS date FROM expenses WHERE user_id = ? AND spent_on >= ? AND spent_on <= ? ORDER BY amount DESC LIMIT 1',
      [userId, startStr, endStr],
    );

    final freqRows = await db.rawQuery(
      'SELECT item_name AS item, COUNT(*) AS count FROM expenses WHERE user_id = ? AND spent_on >= ? AND spent_on <= ? GROUP BY item_name ORDER BY count DESC LIMIT 1',
      [userId, startStr, endStr],
    );

    Map<String, dynamic>? largestPurchase;
    if (largestRows.isNotEmpty) {
      largestPurchase = {
        'item': largestRows.first['item'],
        'amount': (largestRows.first['amount'] as num).toDouble(),
        'date': largestRows.first['date'],
      };
    }

    Map<String, dynamic>? mostFreqItem;
    if (freqRows.isNotEmpty) {
      mostFreqItem = {
        'item': freqRows.first['item'],
        'count': freqRows.first['count'],
      };
    }

    return {'largest_purchase': largestPurchase, 'most_frequent': mostFreqItem};
  }

  Future<List<Map<String, dynamic>>> getCategoryBreakdown(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    final catRows = await _dbHelper.getCategoryTotals(userId, startStr, endStr);
    final list =
        catRows
            .map(
              (row) => {
                'name': row['category'] as String,
                'total': (row['total'] as num).toDouble(),
              },
            )
            .toList();

    list.sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return list;
  }

  String formatCategoryName(String catKey) {
    try {
      final match = _categories.firstWhere((c) => c['key'] == catKey);
      return match['name'] as String;
    } catch (_) {
      final map = {
        'food_drinks': 'Food & Drinks',
        'transportation': 'Transportation',
        'housing': 'Housing',
        'bills_utilities': 'Bills & Utilities',
        'entertainment': 'Entertainment',
        'shopping': 'Shopping',
        'health': 'Health',
        'education': 'Education',
        'travel': 'Travel',
        'work': 'Work',
        'gifts': 'Gifts',
        'other': 'Other',
      };
      return map[catKey] ?? catKey;
    }
  }

  // --- CUSTOM CATEGORY ACTIONS ---
  Future<bool> addCustomCategory({
    required int userId,
    required String name,
    required String key,
    required int iconCode,
  }) async {
    final row = {
      'user_id': userId,
      'name': name,
      'key': key,
      'icon_code': iconCode,
    };
    final id = await _dbHelper.insertCategory(row);
    if (id > 0) {
      _categories = await _dbHelper.getCategories(userId);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> deleteCategory(int id, int userId) async {
    final rowsAffected = await _dbHelper.deleteCategory(id);
    if (rowsAffected > 0) {
      _categories = await _dbHelper.getCategories(userId);
      notifyListeners();
      return true;
    }
    return false;
  }

  // --- BACKUP & RESTORE ACTIONS ---
  Future<Map<String, dynamic>> exportBackup(int userId) async {
    return await _dbHelper.exportBackupData(userId);
  }

  Future<bool> importBackup(int userId, Map<String, dynamic> backup) async {
    try {
      await _dbHelper.importBackupData(userId, backup);
      await fetchAll(userId);
      await fetchLogPage(userId, offset: 0);
      notifyDataChanged();
      return true;
    } catch (e) {
      if (kDebugMode) print("Error importing backup: $e");
      return false;
    }
  }
}

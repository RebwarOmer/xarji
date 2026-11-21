import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/intl.dart';
import 'web_storage.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  static Future<Database>? _dbInitFuture;

  // In-memory data store for Web environment backed by localStorage
  static Map<String, List<Map<String, dynamic>>> _webDb = {
    'users': [],
    'expenses': [],
    'income': [],
    'locks': [],
    'categories': [],
    'debts': [],
    'debt_payments': [],
  };
  static int _webIdCounter = 1;
  static bool _webInitialized = false;

  static void _initWebStorage() {
    if (_webInitialized || !kIsWeb) return;
    _webInitialized = true;
    try {
      final raw = getWebStorage('xarji_web_db');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is List) {
            _webDb[key] = List<Map<String, dynamic>>.from(
              value.map((item) => Map<String, dynamic>.from(item as Map)),
            );
          }
        });
        final counter = getWebStorage('xarji_web_counter');
        if (counter != null) {
          _webIdCounter = int.tryParse(counter) ?? 1;
        }
      }
    } catch (_) {}
  }

  static void _saveWebStorage() {
    if (!kIsWeb) return;
    try {
      setWebStorage('xarji_web_db', jsonEncode(_webDb));
      setWebStorage('xarji_web_counter', _webIdCounter.toString());
    } catch (_) {}
  }

  static List<Map<String, dynamic>> get _webCategories {
    _initWebStorage();
    if (!_webDb.containsKey('categories')) {
      _webDb['categories'] = [];
    }
    return _webDb['categories']!;
  }

  DatabaseHelper._init();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError(
        "SQLite is not supported on Web. Use web methods.",
      );
    }
    if (_db != null) return _db!;
    _dbInitFuture ??= _initDB('xarji.db');
    try {
      _db = await _dbInitFuture!;
      return _db!;
    } catch (e) {
      _dbInitFuture = null;
      rethrow;
    }
  }

  Future<Database> _initDB(String filePath) async {
    if (!kIsWeb &&
        (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onOpen: _onOpenDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        item_name TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        spent_on TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE income (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        source TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        received_on TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE locks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL UNIQUE,
        passcode TEXT NOT NULL,
        is_locked INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        key TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await _createV3Tables(db);
    await _createIndexes(db);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createIndexes(db);
    }
    if (oldVersion < 3) {
      await _createV3Tables(db);
    }
  }

  Future _createV3Tables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        name TEXT NOT NULL,
        total_amount REAL NOT NULL,
        remaining_balance REAL NOT NULL,
        monthly_amount REAL,
        next_due_date TEXT,
        note TEXT,
        created_at TEXT NOT NULL,
        is_paid_off INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS debt_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        debt_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        paid_on TEXT NOT NULL,
        linked_expense_id INTEGER,
        FOREIGN KEY (debt_id) REFERENCES debts (id) ON DELETE CASCADE,
        FOREIGN KEY (linked_expense_id) REFERENCES expenses (id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_debts_user_type ON debts(user_id, type)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_debt_payments_debt ON debt_payments(debt_id)',
    );

    // Seed 'debt_payment' category for existing users
    final debtPaymentIcon = Icons.account_balance_wallet.codePoint;
    await db.execute('''
      INSERT INTO categories (user_id, name, key, icon_code)
      SELECT id, 'Debt Payment', 'debt_payment', $debtPaymentIcon
      FROM users
      WHERE NOT EXISTS (
        SELECT 1 FROM categories WHERE user_id = users.id AND key = 'debt_payment'
      )
    ''');
  }

  Future _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_expenses_user_date ON expenses(user_id, spent_on)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_expenses_user_cat ON expenses(user_id, category)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_income_user_date ON income(user_id, received_on)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_categories_user ON categories(user_id)',
    );
  }

  Future _onOpenDB(Database db) async {
    await db.rawQuery('PRAGMA journal_mode=WAL');
    await db.rawQuery('PRAGMA synchronous=NORMAL');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    // Consolidate any legacy multi-user rows into single local user_id = 1
    await db.execute('''
      INSERT OR IGNORE INTO app_settings (key, value)
      SELECT 'display_name', name FROM users
      WHERE TRIM(name) != '' AND LOWER(TRIM(name)) != 'user'
      ORDER BY id DESC LIMIT 1
    ''');
    await db.execute('UPDATE expenses SET user_id = 1 WHERE user_id != 1');
    await db.execute('UPDATE income SET user_id = 1 WHERE user_id != 1');
    await db.execute('UPDATE debts SET user_id = 1 WHERE user_id != 1');
    await db.execute('''
      DELETE FROM categories WHERE user_id != 1 AND key IN (
        SELECT key FROM categories WHERE user_id = 1
      )
    ''');
    await db.execute('UPDATE categories SET user_id = 1 WHERE user_id != 1');
    await db.execute('''
      DELETE FROM locks WHERE user_id != 1 AND EXISTS (
        SELECT 1 FROM locks WHERE user_id = 1
      )
    ''');
    await db.execute('UPDATE locks SET user_id = 1 WHERE user_id != 1');
  }

  Future<String> getDisplayName() async {
    final settings = await getAppSettings();
    final name = settings['display_name']?.trim();
    return (name != null && name.isNotEmpty) ? name : 'User';
  }

  Future<Map<String, String>> getAppSettings() async {
    if (kIsWeb) {
      try {
        final raw = getWebStorage('xarji_web_settings');
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          return decoded.map((k, v) => MapEntry(k, v.toString()));
        }
      } catch (_) {}
      return {};
    }
    try {
      final db = await database;
      final rows = await db.query('app_settings');
      return {
        for (final r in rows) (r['key'] as String): (r['value'] as String),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> setAppSetting(String key, String value) async {
    if (kIsWeb) {
      try {
        final current = await getAppSettings();
        current[key] = value;
        setWebStorage('xarji_web_settings', jsonEncode(current));
      } catch (_) {}
      return;
    }
    try {
      final db = await database;
      await db.insert(
        'app_settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> createUser(String name, String password) async {
    final cleanName = name.trim();
    if (kIsWeb) {
      _initWebStorage();
      final exists = _webDb['users']!.any(
        (u) => (u['name'] as String).toLowerCase() == cleanName.toLowerCase(),
      );
      if (exists) return null;
      final userId = _webIdCounter++;
      final user = {'id': userId, 'name': cleanName, 'password': password};
      _webDb['users']!.add(user);

      // Prepopulate default categories for web
      for (final cat in _defaultCategoriesList(userId)) {
        _webCategories.add(
          Map<String, dynamic>.from(cat)..['id'] = _webIdCounter++,
        );
      }

      _saveWebStorage();
      return user;
    }

    final db = await database;
    try {
      final existing = await db.query(
        'users',
        where: 'LOWER(name) = LOWER(?)',
        whereArgs: [cleanName],
      );
      if (existing.isNotEmpty) return null;

      final userId = await db.insert('users', {
        'name': cleanName,
        'password': password,
      });

      // Batch-insert default categories
      final batch = db.batch();
      for (final cat in _defaultCategoriesList(userId)) {
        batch.insert('categories', cat);
      }
      await batch.commit(noResult: true);

      return {'id': userId, 'name': cleanName, 'password': password};
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> getOrCreateDefaultUser() async {
    return {'id': 1, 'name': await getDisplayName(), 'password': ''};
  }

  Future<int> updateUserProfile(int userId, String name) async {
    await setAppSetting('display_name', name.trim());
    return 1;
  }

  // --- CATEGORIES OPERATIONS ---
  List<Map<String, dynamic>> _defaultCategoriesList(int userId) {
    return [
      {
        'user_id': userId,
        'name': 'Food & Drinks',
        'key': 'food_drinks',
        'icon_code': Icons.local_dining.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Transportation',
        'key': 'transportation',
        'icon_code': Icons.directions_car.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Housing',
        'key': 'housing',
        'icon_code': Icons.home.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Bills & Utilities',
        'key': 'bills_utilities',
        'icon_code': Icons.receipt_long.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Entertainment',
        'key': 'entertainment',
        'icon_code': Icons.music_note.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Shopping',
        'key': 'shopping',
        'icon_code': Icons.shopping_bag.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Health',
        'key': 'health',
        'icon_code': Icons.favorite.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Education',
        'key': 'education',
        'icon_code': Icons.menu_book.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Travel',
        'key': 'travel',
        'icon_code': Icons.flight.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Work',
        'key': 'work',
        'icon_code': Icons.work.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Gifts',
        'key': 'gifts',
        'icon_code': Icons.card_giftcard.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Debt Payment',
        'key': 'debt_payment',
        'icon_code': Icons.account_balance_wallet.codePoint,
      },
      {
        'user_id': userId,
        'name': 'Other',
        'key': 'other',
        'icon_code': Icons.help.codePoint,
      },
    ];
  }

  Future<List<Map<String, dynamic>>> getCategories(int userId) async {
    if (kIsWeb) {
      final list = _webCategories.where((c) => c['user_id'] == userId).toList();
      if (list.isEmpty) {
        for (final cat in _defaultCategoriesList(userId)) {
          _webCategories.add(
            Map<String, dynamic>.from(cat)..['id'] = _webIdCounter++,
          );
        }
        return _webCategories.where((c) => c['user_id'] == userId).toList();
      }
      return list;
    }

    try {
      final db = await database;
      final list = await db.query(
        'categories',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'id ASC',
      );
      if (list.isEmpty) {
        // Batch-insert defaults
        final batch = db.batch();
        for (final cat in _defaultCategoriesList(userId)) {
          batch.insert('categories', cat);
        }
        await batch.commit(noResult: true);
        return await db.query(
          'categories',
          where: 'user_id = ?',
          whereArgs: [userId],
          orderBy: 'id ASC',
        );
      }
      return list;
    } catch (_) {
      // In case table was missing because database wasn't recreated yet, force creation and fetch
      final db = await database;
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          key TEXT NOT NULL,
          icon_code INTEGER NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');
      final batch = db.batch();
      for (final cat in _defaultCategoriesList(userId)) {
        batch.insert('categories', cat);
      }
      await batch.commit(noResult: true);
      return await db.query(
        'categories',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'id ASC',
      );
    }
  }

  Future<int> insertCategory(Map<String, dynamic> row) async {
    if (kIsWeb) {
      final id = _webIdCounter++;
      final entry = Map<String, dynamic>.from(row)..['id'] = id;
      _webCategories.add(entry);
      return id;
    }
    final db = await database;
    return await db.insert('categories', row);
  }

  Future<int> deleteCategory(int id) async {
    if (kIsWeb) {
      final len = _webCategories.length;
      _webCategories.removeWhere((c) => c['id'] == id);
      return len - _webCategories.length;
    }
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // --- EXPENSE OPERATIONS ---
  Future<int> insertExpense(Map<String, dynamic> row) async {
    if (kIsWeb) {
      _initWebStorage();
      final id = _webIdCounter++;
      final entry = Map<String, dynamic>.from(row)..['id'] = id;
      _webDb['expenses']!.add(entry);
      _saveWebStorage();
      return id;
    }
    final db = await database;
    return await db.insert('expenses', row);
  }

  Future<List<Map<String, dynamic>>> getExpenses(int userId) async {
    if (kIsWeb) {
      _initWebStorage();
      return _webDb['expenses']!.where((e) => e['user_id'] == userId).toList();
    }
    final db = await database;
    return await db.query(
      'expenses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'spent_on DESC, id DESC',
    );
  }

  Future<int> updateExpense(Map<String, dynamic> row) async {
    final id = row['id'];
    if (kIsWeb) {
      _initWebStorage();
      final index = _webDb['expenses']!.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _webDb['expenses']![index] = Map<String, dynamic>.from(row);
        _saveWebStorage();
        return 1;
      }
      return 0;
    }
    final db = await database;
    return await db.update('expenses', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteExpense(int id) async {
    if (kIsWeb) {
      _initWebStorage();
      final lenBefore = _webDb['expenses']!.length;
      _webDb['expenses']!.removeWhere((e) => e['id'] == id);
      _saveWebStorage();
      return lenBefore - _webDb['expenses']!.length;
    }
    final db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // --- INCOME OPERATIONS ---
  Future<int> insertIncome(Map<String, dynamic> row) async {
    if (kIsWeb) {
      _initWebStorage();
      final id = _webIdCounter++;
      final entry = Map<String, dynamic>.from(row)..['id'] = id;
      _webDb['income']!.add(entry);
      _saveWebStorage();
      return id;
    }
    final db = await database;
    return await db.insert('income', row);
  }

  Future<List<Map<String, dynamic>>> getIncome(int userId) async {
    if (kIsWeb) {
      _initWebStorage();
      return _webDb['income']!.where((i) => i['user_id'] == userId).toList();
    }
    final db = await database;
    return await db.query(
      'income',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'received_on DESC, id DESC',
    );
  }

  Future<int> updateIncome(Map<String, dynamic> row) async {
    final id = row['id'];
    if (kIsWeb) {
      _initWebStorage();
      final index = _webDb['income']!.indexWhere((i) => i['id'] == id);
      if (index != -1) {
        _webDb['income']![index] = Map<String, dynamic>.from(row);
        _saveWebStorage();
        return 1;
      }
      return 0;
    }
    final db = await database;
    return await db.update('income', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteIncome(int id) async {
    if (kIsWeb) {
      _initWebStorage();
      final lenBefore = _webDb['income']!.length;
      _webDb['income']!.removeWhere((i) => i['id'] == id);
      _saveWebStorage();
      return lenBefore - _webDb['income']!.length;
    }
    final db = await database;
    return await db.delete('income', where: 'id = ?', whereArgs: [id]);
  }

  // --- SQL AGGREGATION QUERIES ---

  /// Returns {totalExpenses: double, totalIncome: double}
  Future<Map<String, double>> getDashboardTotals(
    int userId, {
    bool includeIncome = true,
  }) async {
    if (kIsWeb) {
      final totalExp = _webDb['expenses']!
          .where((e) => e['user_id'] == userId)
          .fold(0.0, (sum, e) => sum + (e['amount'] as num).toDouble());
      double totalInc = 0.0;
      if (includeIncome) {
        totalInc = _webDb['income']!
            .where((i) => i['user_id'] == userId)
            .fold(0.0, (sum, i) => sum + (i['amount'] as num).toDouble());
      }
      return {'totalExpenses': totalExp, 'totalIncome': totalInc};
    }

    final db = await database;
    final expResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0.0) AS total FROM expenses WHERE user_id = ?',
      [userId],
    );
    final totalExp = (expResult.first['total'] as num).toDouble();

    double totalInc = 0.0;
    if (includeIncome) {
      final incResult = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0.0) AS total FROM income WHERE user_id = ?',
        [userId],
      );
      totalInc = (incResult.first['total'] as num).toDouble();
    }

    return {'totalExpenses': totalExp, 'totalIncome': totalInc};
  }

  /// Returns list of {category: String, total: double} for a date range
  Future<List<Map<String, dynamic>>> getCategoryTotals(
    int userId,
    String startDate,
    String endDate,
  ) async {
    if (kIsWeb) {
      final Map<String, double> grouped = {};
      for (final e in _webDb['expenses']!) {
        if (e['user_id'] != userId) continue;
        final date = e['spent_on'] as String;
        if (date.compareTo(startDate) >= 0 && date.compareTo(endDate) <= 0) {
          final cat = e['category'] as String;
          grouped[cat] =
              (grouped[cat] ?? 0.0) + (e['amount'] as num).toDouble();
        }
      }
      return grouped.entries
          .map((e) => {'category': e.key, 'total': e.value})
          .toList();
    }

    final db = await database;
    return await db.rawQuery(
      'SELECT category, SUM(amount) AS total FROM expenses WHERE user_id = ? AND spent_on >= ? AND spent_on <= ? GROUP BY category',
      [userId, startDate, endDate],
    );
  }

  /// Returns list of {spent_on: String, total: double} for a date range
  Future<List<Map<String, dynamic>>> getDailyExpenseTotals(
    int userId,
    String startDate,
    String endDate,
  ) async {
    if (kIsWeb) {
      final Map<String, double> grouped = {};
      for (final e in _webDb['expenses']!) {
        if (e['user_id'] != userId) continue;
        final date = e['spent_on'] as String;
        if (date.compareTo(startDate) >= 0 && date.compareTo(endDate) <= 0) {
          grouped[date] =
              (grouped[date] ?? 0.0) + (e['amount'] as num).toDouble();
        }
      }
      return grouped.entries
          .map((e) => {'spent_on': e.key, 'total': e.value})
          .toList();
    }

    final db = await database;
    return await db.rawQuery(
      'SELECT spent_on, SUM(amount) AS total FROM expenses WHERE user_id = ? AND spent_on >= ? AND spent_on <= ? GROUP BY spent_on',
      [userId, startDate, endDate],
    );
  }

  /// Paginated combined log entries. Returns expenses + income merged, sorted by date DESC.
  Future<List<Map<String, dynamic>>> getLogEntriesPaginated(
    int userId, {
    required int limit,
    required int offset,
    String? search,
    String? category,
    String? startDate,
    String? endDate,
  }) async {
    if (kIsWeb) {
      // ponytail: web path filters in-memory, pagination via list slicing
      final List<Map<String, dynamic>> combined = [];

      for (final exp in _webDb['expenses']!) {
        if (exp['user_id'] != userId) continue;
        if (category != null &&
            category.isNotEmpty &&
            category != 'income' &&
            exp['category'] != category)
          continue;
        if (category == 'income') continue;
        final date = exp['spent_on'] as String;
        if (startDate != null && date.compareTo(startDate) < 0) continue;
        if (endDate != null && date.compareTo(endDate) > 0) continue;
        if (search != null && search.isNotEmpty) {
          final q = search.toLowerCase();
          if (!(exp['item_name'] as String).toLowerCase().contains(q) &&
              !((exp['note'] ?? '') as String).toLowerCase().contains(q)) {
            continue;
          }
        }
        combined.add({
          'id': exp['id'],
          'type': 'expense',
          'date': date,
          'label': exp['item_name'],
          'amount': (exp['amount'] as num).toDouble(),
          'category': exp['category'],
          'note': exp['note'] ?? '',
        });
      }

      if (category == null || category.isEmpty || category == 'income') {
        for (final inc in _webDb['income']!) {
          if (inc['user_id'] != userId) continue;
          if (category != null && category.isNotEmpty && category != 'income')
            continue;
          final date = inc['received_on'] as String;
          if (startDate != null && date.compareTo(startDate) < 0) continue;
          if (endDate != null && date.compareTo(endDate) > 0) continue;
          if (search != null && search.isNotEmpty) {
            final q = search.toLowerCase();
            if (!(inc['source'] as String).toLowerCase().contains(q) &&
                !((inc['note'] ?? '') as String).toLowerCase().contains(q)) {
              continue;
            }
          }
          combined.add({
            'id': inc['id'],
            'type': 'income',
            'date': date,
            'label': inc['source'],
            'amount': (inc['amount'] as num).toDouble(),
            'category': 'income',
            'note': inc['note'] ?? '',
          });
        }
      }

      combined.sort((a, b) {
        final dc = (b['date'] as String).compareTo(a['date'] as String);
        if (dc != 0) return dc;
        return (b['id'] as int).compareTo(a['id'] as int);
      });

      if (offset >= combined.length) return [];
      final end = (offset + limit).clamp(0, combined.length);
      return combined.sublist(offset, end);
    }

    // SQL: UNION ALL expenses + income with filters, paginated
    final db = await database;

    // Build expense query
    String expWhere = 'user_id = ?';
    final expArgs = <dynamic>[userId];
    if (startDate != null) {
      expWhere += ' AND spent_on >= ?';
      expArgs.add(startDate);
    }
    if (endDate != null) {
      expWhere += ' AND spent_on <= ?';
      expArgs.add(endDate);
    }
    if (category != null && category.isNotEmpty && category != 'income') {
      expWhere += ' AND category = ?';
      expArgs.add(category);
    }
    if (search != null && search.isNotEmpty) {
      expWhere += ' AND (item_name LIKE ? OR note LIKE ?)';
      expArgs.add('%$search%');
      expArgs.add('%$search%');
    }

    // Build income query
    String incWhere = 'user_id = ?';
    final incArgs = <dynamic>[userId];
    if (startDate != null) {
      incWhere += ' AND received_on >= ?';
      incArgs.add(startDate);
    }
    if (endDate != null) {
      incWhere += ' AND received_on <= ?';
      incArgs.add(endDate);
    }
    if (search != null && search.isNotEmpty) {
      incWhere += ' AND (source LIKE ? OR note LIKE ?)';
      incArgs.add('%$search%');
      incArgs.add('%$search%');
    }

    // Skip income subquery entirely if filtering to a specific expense category
    final bool skipIncome =
        category != null && category.isNotEmpty && category != 'income';
    // Skip expenses if filtering to income only
    final bool skipExpenses = category == 'income';

    String query;
    final allArgs = <dynamic>[];

    if (skipExpenses) {
      query = '''
        SELECT id, 'income' AS type, received_on AS date, source AS label, amount, 'income' AS category, COALESCE(note, '') AS note
        FROM income WHERE $incWhere
        ORDER BY date DESC, id DESC
        LIMIT ? OFFSET ?
      ''';
      allArgs.addAll(incArgs);
    } else if (skipIncome) {
      query = '''
        SELECT id, 'expense' AS type, spent_on AS date, item_name AS label, amount, category, COALESCE(note, '') AS note
        FROM expenses WHERE $expWhere
        ORDER BY date DESC, id DESC
        LIMIT ? OFFSET ?
      ''';
      allArgs.addAll(expArgs);
    } else {
      query = '''
        SELECT * FROM (
          SELECT id, 'expense' AS type, spent_on AS date, item_name AS label, amount, category, COALESCE(note, '') AS note
          FROM expenses WHERE $expWhere
          UNION ALL
          SELECT id, 'income' AS type, received_on AS date, source AS label, amount, 'income' AS category, COALESCE(note, '') AS note
          FROM income WHERE $incWhere
        ) ORDER BY date DESC, id DESC
        LIMIT ? OFFSET ?
      ''';
      allArgs.addAll(expArgs);
      allArgs.addAll(incArgs);
    }
    allArgs.add(limit);
    allArgs.add(offset);

    return await db.rawQuery(query, allArgs);
  }

  // --- LOCK OPERATIONS ---
  Future<Map<String, dynamic>?> getIncomeLock(int userId) async {
    if (kIsWeb) {
      try {
        return _webDb['locks']!.firstWhere((l) => l['user_id'] == userId);
      } catch (e) {
        return null;
      }
    }
    final db = await database;
    final results = await db.query(
      'locks',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (results.isNotEmpty) return results.first;
    return null;
  }

  // --- LOCK OPERATIONS ---
  Future<int> setIncomeLock(int userId, String passcode, int isLocked) async {
    if (kIsWeb) {
      final index = _webDb['locks']!.indexWhere((l) => l['user_id'] == userId);
      final row = {
        'id': index != -1 ? _webDb['locks']![index]['id'] : _webIdCounter++,
        'user_id': userId,
        'passcode': passcode,
        'is_locked': isLocked,
      };
      if (index != -1) {
        _webDb['locks']![index] = row;
      } else {
        _webDb['locks']!.add(row);
      }
      return 1;
    }
    final db = await database;
    final existing = await getIncomeLock(userId);
    if (existing != null) {
      return await db.update(
        'locks',
        {'passcode': passcode, 'is_locked': isLocked},
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    } else {
      return await db.insert('locks', {
        'user_id': userId,
        'passcode': passcode,
        'is_locked': isLocked,
      });
    }
  }

  Future<int> removeIncomeLock(int userId) async {
    if (kIsWeb) {
      final len = _webDb['locks']!.length;
      _webDb['locks']!.removeWhere((l) => l['user_id'] == userId);
      return len - _webDb['locks']!.length;
    }
    final db = await database;
    return await db.delete('locks', where: 'user_id = ?', whereArgs: [userId]);
  }

  // --- DEBTS OPERATIONS ---
  Future<int> insertDebt(Map<String, dynamic> row) async {
    final nowStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final totalAmount = (row['total_amount'] as num).toDouble();
    final data = {
      'user_id': row['user_id'],
      'type': row['type'],
      'name': row['name'],
      'total_amount': totalAmount,
      'remaining_balance':
          row['remaining_balance'] != null
              ? (row['remaining_balance'] as num).toDouble()
              : totalAmount,
      'monthly_amount':
          row['monthly_amount'] != null
              ? (row['monthly_amount'] as num).toDouble()
              : null,
      'next_due_date': row['next_due_date'],
      'note': row['note'],
      'created_at': row['created_at'] ?? nowStr,
      'is_paid_off': row['is_paid_off'] ?? 0,
    };

    if (kIsWeb) {
      final id = _webIdCounter++;
      final entry = Map<String, dynamic>.from(data)..['id'] = id;
      _webDb['debts']!.add(entry);
      return id;
    }
    final db = await database;
    return await db.insert('debts', data);
  }

  Future<int> updateDebt(Map<String, dynamic> row) async {
    final id = row['id'] as int;
    final totalAmount = (row['total_amount'] as num).toDouble();

    if (kIsWeb) {
      final payments = _webDb['debt_payments']!.where(
        (p) => p['debt_id'] == id,
      );
      final totalPaid = payments.fold(
        0.0,
        (sum, p) => sum + (p['amount'] as num).toDouble(),
      );
      final newRem = totalAmount - totalPaid;
      final finalRem = newRem < 0 ? 0.0 : newRem;
      final isPaidOff = finalRem <= 0 ? 1 : 0;

      final index = _webDb['debts']!.indexWhere((d) => d['id'] == id);
      if (index != -1) {
        final current = Map<String, dynamic>.from(_webDb['debts']![index]);
        current['name'] = row['name'];
        current['type'] = row['type'];
        current['total_amount'] = totalAmount;
        current['remaining_balance'] = finalRem;
        current['monthly_amount'] =
            row['monthly_amount'] != null
                ? (row['monthly_amount'] as num).toDouble()
                : null;
        current['next_due_date'] = row['next_due_date'];
        current['note'] = row['note'];
        current['is_paid_off'] = isPaidOff;
        _webDb['debts']![index] = current;
        return 1;
      }
      return 0;
    }

    final db = await database;
    final paidResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0.0) as total_paid FROM debt_payments WHERE debt_id = ?',
      [id],
    );
    final totalPaid =
        (paidResult.first['total_paid'] as num?)?.toDouble() ?? 0.0;
    final newRem = totalAmount - totalPaid;
    final finalRem = newRem < 0 ? 0.0 : newRem;
    final isPaidOff = finalRem <= 0 ? 1 : 0;

    final data = <String, dynamic>{
      'name': row['name'],
      'type': row['type'],
      'total_amount': totalAmount,
      'remaining_balance': finalRem,
      'monthly_amount':
          row['monthly_amount'] != null
              ? (row['monthly_amount'] as num).toDouble()
              : null,
      'next_due_date': row['next_due_date'],
      'note': row['note'],
      'is_paid_off': isPaidOff,
    };

    return await db.update('debts', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteDebt(int id) async {
    if (kIsWeb) {
      _webDb['debt_payments']!.removeWhere((p) => p['debt_id'] == id);
      final len = _webDb['debts']!.length;
      _webDb['debts']!.removeWhere((d) => d['id'] == id);
      return len - _webDb['debts']!.length;
    }
    final db = await database;
    return await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getDebts(
    int userId, {
    String? type,
  }) async {
    if (kIsWeb) {
      var list = _webDb['debts']!.where((d) => d['user_id'] == userId).toList();
      if (type != null && type.isNotEmpty) {
        list = list.where((d) => d['type'] == type).toList();
      }
      list.sort((a, b) {
        final paidA = a['is_paid_off'] as int;
        final paidB = b['is_paid_off'] as int;
        if (paidA != paidB) return paidA.compareTo(paidB);
        return (b['created_at'] as String).compareTo(a['created_at'] as String);
      });
      return list;
    }

    final db = await database;
    String whereClause = 'user_id = ?';
    List<dynamic> whereArgs = [userId];
    if (type != null && type.isNotEmpty) {
      whereClause += ' AND type = ?';
      whereArgs.add(type);
    }
    return await db.query(
      'debts',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'is_paid_off ASC, created_at DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getDebtPayments(int debtId) async {
    if (kIsWeb) {
      final list =
          _webDb['debt_payments']!
              .where((p) => p['debt_id'] == debtId)
              .toList();
      list.sort(
        (a, b) => (b['paid_on'] as String).compareTo(a['paid_on'] as String),
      );
      return list;
    }
    final db = await database;
    return await db.query(
      'debt_payments',
      where: 'debt_id = ?',
      whereArgs: [debtId],
      orderBy: 'paid_on DESC, id DESC',
    );
  }

  Future<bool> logDebtPayment(
    int debtId,
    double amount,
    String paidOn, {
    String? nextDueDate,
  }) async {
    if (kIsWeb) {
      final debtIndex = _webDb['debts']!.indexWhere((d) => d['id'] == debtId);
      if (debtIndex == -1) return false;
      final debt = Map<String, dynamic>.from(_webDb['debts']![debtIndex]);
      final userId = debt['user_id'] as int;
      final debtName = debt['name'] as String;

      final expenseId = _webIdCounter++;
      _webDb['expenses']!.add({
        'id': expenseId,
        'user_id': userId,
        'item_name': debtName,
        'amount': amount,
        'category': 'debt_payment',
        'note': 'Payment for $debtName',
        'spent_on': paidOn,
      });

      final paymentId = _webIdCounter++;
      _webDb['debt_payments']!.add({
        'id': paymentId,
        'debt_id': debtId,
        'amount': amount,
        'paid_on': paidOn,
        'linked_expense_id': expenseId,
      });

      double currentRem = (debt['remaining_balance'] as num).toDouble();
      double newRem = currentRem - amount;
      if (newRem < 0) newRem = 0.0;
      int isPaidOff = newRem <= 0 ? 1 : 0;
      debt['remaining_balance'] = newRem;
      debt['is_paid_off'] = isPaidOff;

      if (debt['type'] == 'finance' &&
          nextDueDate != null &&
          nextDueDate.isNotEmpty) {
        debt['next_due_date'] = nextDueDate;
      }
      _webDb['debts']![debtIndex] = debt;
      return true;
    }

    final db = await database;
    try {
      return await db.transaction<bool>((txn) async {
        final debtsResult = await txn.query(
          'debts',
          where: 'id = ?',
          whereArgs: [debtId],
        );
        if (debtsResult.isEmpty) return false;
        final debt = debtsResult.first;

        final userId = debt['user_id'] as int;
        final debtName = debt['name'] as String;
        final debtType = debt['type'] as String;

        // 1. Insert expense row
        final expenseId = await txn.insert('expenses', {
          'user_id': userId,
          'item_name': debtName,
          'amount': amount,
          'category': 'debt_payment',
          'note': 'Payment for $debtName',
          'spent_on': paidOn,
        });

        // 2. Insert debt_payments row
        await txn.insert('debt_payments', {
          'debt_id': debtId,
          'amount': amount,
          'paid_on': paidOn,
          'linked_expense_id': expenseId,
        });

        // 3. Decrement remaining_balance
        double currentRem = (debt['remaining_balance'] as num).toDouble();
        double newRem = currentRem - amount;
        if (newRem < 0) newRem = 0.0;
        int isPaidOff = newRem <= 0 ? 1 : 0;

        final updateData = <String, dynamic>{
          'remaining_balance': newRem,
          'is_paid_off': isPaidOff,
        };

        // 4. Update next_due_date if finance type
        if (debtType == 'finance' &&
            nextDueDate != null &&
            nextDueDate.isNotEmpty) {
          updateData['next_due_date'] = nextDueDate;
        }

        await txn.update(
          'debts',
          updateData,
          where: 'id = ?',
          whereArgs: [debtId],
        );

        return true;
      });
    } catch (e) {
      if (kDebugMode) print("Error logging debt payment: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> getDebtSummary(int userId) async {
    final now = DateTime.now();
    final sevenDaysStr = DateFormat(
      'yyyy-MM-dd',
    ).format(now.add(const Duration(days: 7)));

    if (kIsWeb) {
      final userDebts =
          _webDb['debts']!
              .where((d) => d['user_id'] == userId && d['is_paid_off'] == 0)
              .toList();
      double totalDebt = 0.0;
      double totalFinance = 0.0;
      int upcomingCount = 0;

      for (final d in userDebts) {
        final rem = (d['remaining_balance'] as num).toDouble();
        final type = d['type'] as String;
        if (type == 'debt') {
          totalDebt += rem;
        } else if (type == 'finance') {
          totalFinance += rem;
          final dueDateStr = d['next_due_date'] as String?;
          if (dueDateStr != null &&
              dueDateStr.isNotEmpty &&
              dueDateStr.compareTo(sevenDaysStr) <= 0) {
            upcomingCount++;
          }
        }
      }
      return {
        'totalDebt': totalDebt,
        'totalFinance': totalFinance,
        'totalRemaining': totalDebt + totalFinance,
        'upcomingCount': upcomingCount,
      };
    }

    final db = await database;
    final results = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN type = 'debt' AND is_paid_off = 0 THEN remaining_balance ELSE 0 END), 0.0) AS total_debt,
        COALESCE(SUM(CASE WHEN type = 'finance' AND is_paid_off = 0 THEN remaining_balance ELSE 0 END), 0.0) AS total_finance,
        COUNT(CASE WHEN type = 'finance' AND is_paid_off = 0 AND next_due_date IS NOT NULL AND next_due_date != '' AND next_due_date <= ? THEN 1 END) AS upcoming_count
      FROM debts
      WHERE user_id = ?
    ''',
      [sevenDaysStr, userId],
    );

    if (results.isEmpty) {
      return {
        'totalDebt': 0.0,
        'totalFinance': 0.0,
        'totalRemaining': 0.0,
        'upcomingCount': 0,
      };
    }

    final row = results.first;
    final totalDebt = (row['total_debt'] as num?)?.toDouble() ?? 0.0;
    final totalFinance = (row['total_finance'] as num?)?.toDouble() ?? 0.0;
    final upcomingCount = (row['upcoming_count'] as num?)?.toInt() ?? 0;

    return {
      'totalDebt': totalDebt,
      'totalFinance': totalFinance,
      'totalRemaining': totalDebt + totalFinance,
      'upcomingCount': upcomingCount,
    };
  }

  // --- DATA BACKUP / RESTORE OPERATIONS ---
  Future<Map<String, dynamic>> exportBackupData(int userId) async {
    final expenses = await getExpenses(userId);
    final income = await getIncome(userId);
    final categories = await getCategories(userId);
    final debts = await getDebts(userId);

    List<Map<String, dynamic>> debtPayments = [];
    if (kIsWeb) {
      final debtIds = debts.map((d) => d['id']).toSet();
      debtPayments =
          _webDb['debt_payments']!
              .where((p) => debtIds.contains(p['debt_id']))
              .toList();
    } else {
      final db = await database;
      debtPayments = await db.rawQuery(
        '''
        SELECT p.* FROM debt_payments p
        INNER JOIN debts d ON p.debt_id = d.id
        WHERE d.user_id = ?
      ''',
        [userId],
      );
    }

    return {
      'expenses': expenses,
      'income': income,
      'categories': categories,
      'debts': debts,
      'debt_payments': debtPayments,
    };
  }

  double _toDouble(dynamic value, [double fallback = 0.0]) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  String? _dateOnly(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    if (s.isEmpty) return null;
    return s.length >= 10 ? s.substring(0, 10) : s;
  }

  String _normalizeDebtType(dynamic rawType) {
    final t = rawType?.toString().trim().toLowerCase() ?? 'debt';
    if (t == 'qist' || t == 'finance') return 'finance';
    return 'debt';
  }

  Future<void> importBackupData(int userId, Map<String, dynamic> backup) async {
    const validKeys = {
      'expenses',
      'income',
      'incomes',
      'categories',
      'debts',
      'qarzs',
      'debt_payments',
    };
    if (!backup.keys.any(validKeys.contains)) {
      throw const FormatException('Unrecognized backup format');
    }

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final nowStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final rawExpenses = backup['expenses'] as List?;
    final rawIncomes = (backup['income'] ?? backup['incomes']) as List?;
    final rawCategories = backup['categories'] as List?;
    final rawDebts = (backup['debts'] ?? backup['qarzs']) as List?;
    final rawPayments = backup['debt_payments'] as List?;

    Map<String, dynamic> normalizeExpense(Map exp) => {
      'user_id': userId,
      'item_name': (exp['item_name'] ?? '').toString(),
      'amount': _toDouble(exp['amount']),
      'category': (exp['category'] ?? 'other').toString(),
      'note': exp['note']?.toString(),
      'spent_on': _dateOnly(exp['spent_on']) ?? todayStr,
    };

    Map<String, dynamic> normalizeIncome(Map inc) => {
      'user_id': userId,
      'source': (inc['source'] ?? '').toString(),
      'amount': _toDouble(inc['amount']),
      'note': inc['note']?.toString(),
      'received_on': _dateOnly(inc['received_on']) ?? todayStr,
    };

    Map<String, dynamic> normalizeDebt(Map d) {
      final totalAmount = _toDouble(d['total_amount']);
      final remainingBalance =
          d['remaining_balance'] != null
              ? _toDouble(d['remaining_balance'])
              : totalAmount;
      final monthlyRaw = d['monthly_amount'] ?? d['monthly_payment'];
      final rawPaidOff = d['is_paid_off'];
      final isPaidOff =
          rawPaidOff != null
              ? (rawPaidOff == true || rawPaidOff == 1 ? 1 : 0)
              : (remainingBalance <= 0 ? 1 : 0);
      return {
        'user_id': userId,
        'type': _normalizeDebtType(d['type']),
        'name': (d['name'] ?? d['title'] ?? '').toString(),
        'total_amount': totalAmount,
        'remaining_balance': remainingBalance,
        'monthly_amount': monthlyRaw != null ? _toDouble(monthlyRaw) : null,
        'next_due_date': _dateOnly(d['next_due_date'] ?? d['due_date']),
        'note': d['note']?.toString(),
        'created_at': (d['created_at'] ?? nowStr).toString(),
        'is_paid_off': isPaidOff,
      };
    }

    // Build category list: keep imported categories (mobile or web slug format)
    // and ensure all built-in defaults exist.
    final normalizedCategories = <Map<String, dynamic>>[];
    final seenCatKeys = <String>{};
    if (rawCategories != null) {
      for (final raw in rawCategories) {
        if (raw is! Map) continue;
        final name = (raw['name'] ?? '').toString().trim();
        var key = (raw['key'] ?? raw['slug'] ?? '').toString().trim();
        if (key.isEmpty && name.isNotEmpty) {
          key = name
              .toLowerCase()
              .replaceAll(RegExp(r'\s+'), '_')
              .replaceAll(RegExp(r'[^a-z0-9_]'), '');
        }
        if (key.isEmpty || !seenCatKeys.add(key)) continue;
        final iconCode =
            raw['icon_code'] is int
                ? raw['icon_code'] as int
                : Icons.stars.codePoint;
        normalizedCategories.add({
          'user_id': userId,
          'name': name.isNotEmpty ? name : key,
          'key': key,
          'icon_code': iconCode,
        });
      }
    }
    for (final def in _defaultCategoriesList(userId)) {
      if (seenCatKeys.add(def['key'] as String)) {
        normalizedCategories.add(def);
      }
    }

    if (kIsWeb) {
      _initWebStorage();
      _webDb['expenses']!.removeWhere((e) => e['user_id'] == userId);
      _webDb['income']!.removeWhere((i) => i['user_id'] == userId);
      _webCategories.removeWhere((c) => c['user_id'] == userId);
      final userDebtIds =
          _webDb['debts']!
              .where((d) => d['user_id'] == userId)
              .map((d) => d['id'])
              .toSet();
      _webDb['debt_payments']!.removeWhere(
        (p) => userDebtIds.contains(p['debt_id']),
      );
      _webDb['debts']!.removeWhere((d) => d['user_id'] == userId);

      final expenseIdMap = <int, int>{};
      if (rawExpenses != null) {
        for (final exp in rawExpenses) {
          if (exp is! Map) continue;
          final oldId = exp['id'] is int ? exp['id'] as int : null;
          final newId = _webIdCounter++;
          _webDb['expenses']!.add(normalizeExpense(exp)..['id'] = newId);
          if (oldId != null) expenseIdMap[oldId] = newId;
        }
      }
      if (rawIncomes != null) {
        for (final inc in rawIncomes) {
          if (inc is! Map) continue;
          _webDb['income']!.add(
            normalizeIncome(inc)..['id'] = _webIdCounter++,
          );
        }
      }
      for (final cat in normalizedCategories) {
        _webCategories.add(
          Map<String, dynamic>.from(cat)..['id'] = _webIdCounter++,
        );
      }

      final debtIdMap = <int, int>{};
      if (rawDebts != null) {
        for (final d in rawDebts) {
          if (d is! Map) continue;
          final oldId = d['id'] is int ? d['id'] as int : null;
          final newId = _webIdCounter++;
          _webDb['debts']!.add(normalizeDebt(d)..['id'] = newId);
          if (oldId != null) debtIdMap[oldId] = newId;
        }
      }
      if (rawPayments != null) {
        for (final p in rawPayments) {
          if (p is! Map) continue;
          final oldDebtId = p['debt_id'] is int ? p['debt_id'] as int : null;
          final newDebtId = oldDebtId != null ? debtIdMap[oldDebtId] : null;
          if (newDebtId == null) continue;
          final oldExpId =
              p['linked_expense_id'] is int
                  ? p['linked_expense_id'] as int
                  : null;
          final newExpId = oldExpId != null ? expenseIdMap[oldExpId] : null;

          _webDb['debt_payments']!.add({
            'id': _webIdCounter++,
            'debt_id': newDebtId,
            'amount': _toDouble(p['amount']),
            'paid_on': _dateOnly(p['paid_on']) ?? todayStr,
            'linked_expense_id': newExpId,
          });
        }
      }
      _saveWebStorage();
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('expenses', where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete('income', where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete('categories', where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete('debts', where: 'user_id = ?', whereArgs: [userId]);

      final expenseIdMap = <int, int>{};
      if (rawExpenses != null) {
        for (final exp in rawExpenses) {
          if (exp is! Map) continue;
          final oldId = exp['id'] is int ? exp['id'] as int : null;
          final newId = await txn.insert('expenses', normalizeExpense(exp));
          if (oldId != null) expenseIdMap[oldId] = newId;
        }
      }
      if (rawIncomes != null) {
        for (final inc in rawIncomes) {
          if (inc is! Map) continue;
          await txn.insert('income', normalizeIncome(inc));
        }
      }
      for (final cat in normalizedCategories) {
        await txn.insert('categories', cat);
      }

      final debtIdMap = <int, int>{};
      if (rawDebts != null) {
        for (final d in rawDebts) {
          if (d is! Map) continue;
          final oldId = d['id'] is int ? d['id'] as int : null;
          final newId = await txn.insert('debts', normalizeDebt(d));
          if (oldId != null) debtIdMap[oldId] = newId;
        }
      }
      if (rawPayments != null) {
        for (final p in rawPayments) {
          if (p is! Map) continue;
          final oldDebtId = p['debt_id'] is int ? p['debt_id'] as int : null;
          final newDebtId = oldDebtId != null ? debtIdMap[oldDebtId] : null;
          if (newDebtId == null) continue;
          final oldExpId =
              p['linked_expense_id'] is int
                  ? p['linked_expense_id'] as int
                  : null;
          final newExpId = oldExpId != null ? expenseIdMap[oldExpId] : null;

          await txn.insert('debt_payments', {
            'debt_id': newDebtId,
            'amount': _toDouble(p['amount']),
            'paid_on': _dateOnly(p['paid_on']) ?? todayStr,
            'linked_expense_id': newExpId,
          });
        }
      }
    });
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('imports web backup JSON (xarji_backup_2026-11-21.json) and qarzs/categories', () async {
    final db = DatabaseHelper.instance;
    final user = await db.createUser(
      'backup_tester_${DateTime.now().millisecondsSinceEpoch}',
      '',
    );
    final userId = user!['id'] as int;

    final raw = await File('../xarji_backup_2026-11-21.json').readAsString();
    final backup = jsonDecode(raw) as Map<String, dynamic>;

    await db.importBackupData(userId, backup);

    final expenses = await db.getExpenses(userId);
    final incomes = await db.getIncome(userId);
    final categories = await db.getCategories(userId);

    expect(expenses.length, equals((backup['expenses'] as List).length));
    expect(incomes.length, equals((backup['incomes'] as List).length));
    expect(categories.any((c) => c['key'] == 'food_drinks'), isTrue);
    expect(categories.any((c) => c['key'] == 'transportation'), isTrue);

    // Also verify web qarzs + custom categories mapping
    await db.importBackupData(userId, {
      'version': 1,
      'incomes': [],
      'expenses': [],
      'qarzs': [
        {
          'type': 'qist',
          'title': 'Car Installment',
          'total_amount': 1000000,
          'remaining_balance': 600000,
          'monthly_payment': 100000,
          'due_date': '2026-12-01',
          'created_at': '2026-11-01T10:00:00+00:00',
        },
        {
          'type': 'qarz',
          'title': 'Friend Loan',
          'total_amount': 50000,
          'remaining_balance': 0,
          'monthly_payment': null,
          'due_date': '2026-11-15',
        },
      ],
      'categories': [
        {'name': 'Coffee', 'slug': 'coffee', 'icon': 'Coffee'},
      ],
    });

    final debts = await db.getDebts(userId);
    expect(debts.length, equals(2));
    final finance = debts.firstWhere((d) => d['name'] == 'Car Installment');
    expect(finance['type'], equals('finance'));
    expect(finance['monthly_amount'], equals(100000.0));
    expect(finance['next_due_date'], equals('2026-12-01'));
    expect(finance['is_paid_off'], equals(0));

    final paidDebt = debts.firstWhere((d) => d['name'] == 'Friend Loan');
    expect(paidDebt['type'], equals('debt'));
    expect(paidDebt['is_paid_off'], equals(1));

    final catsAfter = await db.getCategories(userId);
    expect(catsAfter.any((c) => c['key'] == 'coffee'), isTrue);
    expect(catsAfter.any((c) => c['key'] == 'food_drinks'), isTrue);
  });

  test('display name is independent of user table and ignores user/email in backup JSON', () async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.updateUserProfile(1, 'Rebwar');
    expect(await dbHelper.getDisplayName(), equals('Rebwar'));

    await dbHelper.importBackupData(1, {
      'user': {'name': 'Ignored Web User', 'email': 'test@example.com'},
      'users': [{'id': 99, 'name': 'Ignored', 'email': 'test@example.com'}],
      'expenses': [
        {
          'user_id': 99,
          'item_name': 'Coffee',
          'amount': 2500.0,
          'category': 'food_drinks',
          'spent_on': '2026-11-21',
        },
      ],
    });

    expect(await dbHelper.getDisplayName(), equals('Rebwar'));
    final expenses = await dbHelper.getExpenses(1);
    expect(expenses.length, equals(1));
    expect(expenses.first['item_name'], equals('Coffee'));
  });
}

import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'xarji.db');
  print('Opening SQLite database at: $path');

  final db = await openDatabase(path);

  // Find all users
  final users = await db.query('users');
  if (users.isEmpty) {
    print('No users found in database. Please log in or create a user first.');
    await db.close();
    return;
  }

  for (final user in users) {
    final userId = user['id'] as int;
    final userName = user['name'] as String;
    print('Processing user ID $userId ($userName)...');

    // 1. Wipe data tables for user (keep users, categories, locks)
    await db.delete('expenses', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('income', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete(
      'debt_payments',
      where: 'debt_id IN (SELECT id FROM debts WHERE user_id = ?)',
      whereArgs: [userId],
    );
    await db.delete('debts', where: 'user_id = ?', whereArgs: [userId]);

    print('Wiped expenses, income, debts, and debt_payments for user $userId.');

    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final yesterdayStr = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 1)));
    final d2Str = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 2)));
    final d3Str = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 3)));
    final d5Str = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 5)));
    final d7Str = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 7)));
    final d10Str = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 10)));
    final d15Str = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 15)));

    // 2. Seed Expenses
    final sampleExpenses = [
      {
        'user_id': userId,
        'item_name': 'Supermarket & Groceries',
        'amount': 45000.0,
        'category': 'shopping',
        'note': 'Weekly food supplies',
        'spent_on': todayStr,
      },
      {
        'user_id': userId,
        'amount': 28000.0,
        'item_name': 'Restaurant & Coffee',
        'category': 'food_drinks',
        'note': 'Lunch with colleagues',
        'spent_on': todayStr,
      },
      {
        'user_id': userId,
        'item_name': 'Fuel & Petrol',
        'amount': 35000.0,
        'category': 'transportation',
        'note': 'Full tank',
        'spent_on': yesterdayStr,
      },
      {
        'user_id': userId,
        'item_name': 'Internet Subscription',
        'amount': 30000.0,
        'category': 'bills_utilities',
        'note': 'FTTH 50Mbps',
        'spent_on': d2Str,
      },
      {
        'user_id': userId,
        'item_name': 'Electricity & Generator',
        'amount': 65000.0,
        'category': 'bills_utilities',
        'note': 'Neighborhood generator fee',
        'spent_on': d3Str,
      },
      {
        'user_id': userId,
        'item_name': 'Clothes & Shoes',
        'amount': 85000.0,
        'category': 'shopping',
        'note': 'Summer collection',
        'spent_on': d5Str,
      },
      {
        'user_id': userId,
        'item_name': 'Gym Membership',
        'amount': 40000.0,
        'category': 'health',
        'note': 'Monthly pass',
        'spent_on': d7Str,
      },
      {
        'user_id': userId,
        'item_name': 'Family Dinner',
        'amount': 52000.0,
        'category': 'food_drinks',
        'note': 'Weekend treat',
        'spent_on': d10Str,
      },
      {
        'user_id': userId,
        'item_name': 'Books & Stationery',
        'amount': 22000.0,
        'category': 'education',
        'note': 'Technical books',
        'spent_on': d15Str,
      },
    ];

    for (final exp in sampleExpenses) {
      await db.insert('expenses', exp);
    }
    print('Seeded ${sampleExpenses.length} expense entries.');

    // 3. Seed Income
    final sampleIncome = [
      {
        'user_id': userId,
        'source': 'Monthly Salary',
        'amount': 1500000.0,
        'note': 'Base compensation',
        'received_on': d15Str,
      },
      {
        'user_id': userId,
        'source': 'Freelance Software Project',
        'amount': 450000.0,
        'note': 'Mobile UI design & dev',
        'received_on': d5Str,
      },
      {
        'user_id': userId,
        'source': 'Consulting Service',
        'amount': 250000.0,
        'note': 'Tech advice session',
        'received_on': yesterdayStr,
      },
    ];

    for (final inc in sampleIncome) {
      await db.insert('income', inc);
    }
    print('Seeded ${sampleIncome.length} income entries.');

    // 4. Seed Debts & Finance
    final dueSoonDateStr = DateFormat(
      'yyyy-MM-dd',
    ).format(now.add(const Duration(days: 4)));
    final futureDueDateStr = DateFormat(
      'yyyy-MM-dd',
    ).format(now.add(const Duration(days: 20)));

    final carFinanceId = await db.insert('debts', {
      'user_id': userId,
      'type': 'finance',
      'name': 'Car Installment',
      'total_amount': 4800000.0,
      'remaining_balance': 1200000.0,
      'monthly_amount': 200000.0,
      'next_due_date': dueSoonDateStr,
      'note': 'Kia Sportage monthly installment',
      'created_at': d15Str,
      'is_paid_off': 0,
    });

    final homeFinanceId = await db.insert('debts', {
      'user_id': userId,
      'type': 'finance',
      'name': 'Home Appliances',
      'total_amount': 1500000.0,
      'remaining_balance': 600000.0,
      'monthly_amount': 150000.0,
      'next_due_date': futureDueDateStr,
      'note': 'Smart TV & AC unit',
      'created_at': d10Str,
      'is_paid_off': 0,
    });

    final kawaDebtId = await db.insert('debts', {
      'user_id': userId,
      'type': 'debt',
      'name': 'Kawa - Hardware Store',
      'total_amount': 350000.0,
      'remaining_balance': 150000.0,
      'monthly_amount': null,
      'next_due_date': null,
      'note': 'House renovation materials',
      'created_at': d7Str,
      'is_paid_off': 0,
    });

    await db.insert('debts', {
      'user_id': userId,
      'type': 'debt',
      'name': 'Ahmad - Personal Loan',
      'total_amount': 200000.0,
      'remaining_balance': 50000.0,
      'monthly_amount': null,
      'next_due_date': null,
      'note': 'Personal borrowing',
      'created_at': d5Str,
      'is_paid_off': 0,
    });

    await db.insert('debts', {
      'user_id': userId,
      'type': 'finance',
      'name': 'Laptop Financing',
      'total_amount': 800000.0,
      'remaining_balance': 0.0,
      'monthly_amount': 100000.0,
      'next_due_date': null,
      'note': 'MacBook Air - Fully Paid Off!',
      'created_at': d15Str,
      'is_paid_off': 1,
    });

    print('Seeded 5 debt & finance entries.');

    // 5. Seed Debt Payments (with linked expenses under debt_payment category)
    final payments = [
      {
        'debt_id': carFinanceId,
        'debt_name': 'Car Installment',
        'amount': 200000.0,
        'paid_on': yesterdayStr,
      },
      {
        'debt_id': homeFinanceId,
        'debt_name': 'Home Appliances',
        'amount': 150000.0,
        'paid_on': d5Str,
      },
      {
        'debt_id': kawaDebtId,
        'debt_name': 'Kawa - Hardware Store',
        'amount': 200000.0,
        'paid_on': d3Str,
      },
    ];

    for (final p in payments) {
      final expId = await db.insert('expenses', {
        'user_id': userId,
        'item_name': p['debt_name'],
        'amount': p['amount'],
        'category': 'debt_payment',
        'note': 'Payment for ${p['debt_name']}',
        'spent_on': p['paid_on'],
      });

      await db.insert('debt_payments', {
        'debt_id': p['debt_id'],
        'amount': p['amount'],
        'paid_on': p['paid_on'],
        'linked_expense_id': expId,
      });
    }

    print('Seeded payment history and linked debt_payment expense entries.');
  }

  await db.close();
  print('Done! Demo data successfully seeded for release screenshots.');
}

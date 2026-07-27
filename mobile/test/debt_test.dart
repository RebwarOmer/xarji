import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mobile/services/database_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('DatabaseHelper Qerz debts operations test', () async {
    final dbHelper = DatabaseHelper.instance;

    final testName = 'qerz_tester_${DateTime.now().millisecondsSinceEpoch}';
    final user = await dbHelper.createUser(testName, 'pass123');
    expect(user, isNotNull);
    final userId = user!['id'] as int;

    // 1. Insert Debt
    final debtId = await dbHelper.insertDebt({
      'user_id': userId,
      'type': 'debt',
      'name': 'Friend Loan',
      'total_amount': 100000.0,
      'note': 'Test debt note',
    });
    expect(debtId, greaterThan(0));

    // 2. Insert Finance
    final financeId = await dbHelper.insertDebt({
      'user_id': userId,
      'type': 'finance',
      'name': 'Phone Installment',
      'total_amount': 500000.0,
      'monthly_amount': 50000.0,
      'next_due_date': '2026-08-01',
    });
    expect(financeId, greaterThan(0));

    // Fetch debts
    var debts = await dbHelper.getDebts(userId);
    expect(debts.length, equals(2));

    // 3. Log Debt Payment
    final paidSuccess = await dbHelper.logDebtPayment(
      debtId,
      40000.0,
      '2026-07-28',
    );
    expect(paidSuccess, isTrue);

    debts = await dbHelper.getDebts(userId);
    final updatedDebt = debts.firstWhere((d) => d['id'] == debtId);
    expect(updatedDebt['remaining_balance'], equals(60000.0));
    expect(updatedDebt['is_paid_off'], equals(0));

    // Check inserted expense in 'expenses' table
    final expenses = await dbHelper.getExpenses(userId);
    final paymentExpense = expenses.firstWhere(
      (e) => e['item_name'] == 'Friend Loan',
    );
    expect(paymentExpense['amount'], equals(40000.0));
    expect(paymentExpense['category'], equals('debt_payment'));

    // Check payment history
    final payments = await dbHelper.getDebtPayments(debtId);
    expect(payments.length, equals(1));
    expect(payments.first['amount'], equals(40000.0));

    // 4. Log Finance Payment with Next Due Date Renewal
    final financeSuccess = await dbHelper.logDebtPayment(
      financeId,
      50000.0,
      '2026-07-28',
      nextDueDate: '2026-09-01',
    );
    expect(financeSuccess, isTrue);

    debts = await dbHelper.getDebts(userId);
    final updatedFinance = debts.firstWhere((d) => d['id'] == financeId);
    expect(updatedFinance['remaining_balance'], equals(450000.0));
    expect(updatedFinance['next_due_date'], equals('2026-09-01'));

    // 5. Test Total Amount Edit Recalculation
    // Updating total_amount from 100000 to 120000. Total paid is 40000, so remaining should be 80000.
    final editCount = await dbHelper.updateDebt({
      'id': debtId,
      'name': 'Friend Loan Updated',
      'type': 'debt',
      'total_amount': 120000.0,
    });
    expect(editCount, equals(1));

    debts = await dbHelper.getDebts(userId);
    final reCalculatedDebt = debts.firstWhere((d) => d['id'] == debtId);
    expect(reCalculatedDebt['remaining_balance'], equals(80000.0));

    // 6. Test Debt Summary Aggregate
    final summary = await dbHelper.getDebtSummary(userId);
    expect(summary['totalDebt'], equals(80000.0));
    expect(summary['totalFinance'], equals(450000.0));
    expect(summary['totalRemaining'], equals(530000.0));

    // 7. Backup Export & Import Test
    final backup = await dbHelper.exportBackupData(userId);
    expect(backup['debts'], isNotNull);
    expect((backup['debts'] as List).length, equals(2));
    expect(backup['debt_payments'], isNotNull);
    expect((backup['debt_payments'] as List).length, equals(2));

    // Restore backup
    await dbHelper.importBackupData(userId, backup);
    final restoredDebts = await dbHelper.getDebts(userId);
    expect(restoredDebts.length, equals(2));
  });
}

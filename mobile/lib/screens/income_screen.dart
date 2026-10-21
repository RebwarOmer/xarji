import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/settings_provider.dart';

import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/lock_provider.dart';
import '../utils/l10n.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passcodeFormKey = GlobalKey<FormState>();

  final _sourceController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final _passcodeController = TextEditingController();
  final _confirmPasscodeController = TextEditingController();
  final _currentPasscodeController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      final lockProvider = Provider.of<LockProvider>(context, listen: false);
      final isLocked = lockProvider.lockEnabled && lockProvider.locked;
      if (user != null && !isLocked) {
        Provider.of<TransactionProvider>(
          context,
          listen: false,
        ).fetchIncome(user['id'] as int);
      }
    });
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _passcodeController.dispose();
    _confirmPasscodeController.dispose();
    _currentPasscodeController.dispose();
    super.dispose();
  }

  String _formatMoney(double value) {
    return Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).formatMoney(value);
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFB8F4D2),
              onPrimary: Color(0xFF162033),
              surface: Color(0xFF111A2B),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF0D1321),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitIncome() async {
    if (!_formKey.currentState!.validate()) return;

    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user == null) return;
    final userId = user['id'] as int;

    final txProvider = Provider.of<TransactionProvider>(context, listen: false);

    final success = await txProvider.addIncome(
      userId: userId,
      source: _sourceController.text.trim(),
      amount: double.parse(_amountController.text),
      note: _noteController.text.trim(),
      receivedOn: DateFormat('yyyy-MM-dd').format(_selectedDate),
    );

    if (success && mounted) {
      _sourceController.clear();
      _amountController.clear();
      _noteController.clear();
      setState(() {
        _selectedDate = DateTime.now();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.tr(context, 'income_logged'))),
      );
    }
  }

  void _openEditModal(Map<String, dynamic> income) {
    final editSourceController = TextEditingController(
      text: income['source'] as String,
    );
    final editAmountController = TextEditingController(
      text: (income['amount'] as num).toString(),
    );
    final editNoteController = TextEditingController(
      text: income['note'] as String? ?? '',
    );
    DateTime editDate =
        DateTime.tryParse(income['received_on'] as String) ?? DateTime.now();
    final editKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF111A2B),
              title: Text(
                L10n.tr(context, 'edit_income'),
                style: const TextStyle(color: Colors.white),
              ),
              content: Form(
                key: editKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel(L10n.tr(context, 'source')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: editSourceController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(""),
                        validator:
                            (val) =>
                                val == null || val.isEmpty
                                    ? L10n.tr(context, 'required')
                                    : null,
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'amount_iqd')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: editAmountController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(""),
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return L10n.tr(context, 'required');
                          if (double.tryParse(val) == null ||
                              double.parse(val) <= 0) {
                            return L10n.tr(context, 'must_be_positive');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'note')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: editNoteController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(""),
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'received_on')),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: editDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              editDate = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1321),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('yyyy-MM-dd').format(editDate),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today,
                                color: Color(0xFFB8F4D2),
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    L10n.tr(context, 'cancel'),
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    if (!editKey.currentState!.validate()) return;
                    final user =
                        Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        ).currentUser;
                    if (user == null) return;
                    final userId = user['id'] as int;

                    final success = await Provider.of<TransactionProvider>(
                      context,
                      listen: false,
                    ).updateIncome(
                      id: income['id'] as int,
                      userId: userId,
                      source: editSourceController.text.trim(),
                      amount: double.parse(editAmountController.text),
                      note: editNoteController.text.trim(),
                      receivedOn: DateFormat('yyyy-MM-dd').format(editDate),
                    );

                    if (success && context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(L10n.tr(context, 'income_updated')),
                        ),
                      );
                    }
                  },
                  child: Text(
                    L10n.tr(context, 'save'),
                    style: const TextStyle(color: Color(0xFFB8F4D2)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteIncome(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF111A2B),
            title: Text(
              L10n.tr(context, 'delete_income'),
              style: const TextStyle(color: Colors.white),
            ),
            content: Text(
              L10n.tr(context, 'delete_confirm'),
              style: const TextStyle(color: Color(0xFFCBD5E1)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  L10n.tr(context, 'cancel'),
                  style: const TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  L10n.tr(context, 'delete'),
                  style: const TextStyle(color: Color(0xFFFF947A)),
                ),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user == null) return;
      final userId = user['id'] as int;

      final success = await Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).deleteIncome(id, userId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.tr(context, 'income_deleted'))),
        );
      }
    }
  }

  // SECURE UNLOCK INTERFACE OVERLAY
  Widget _buildPasscodeUnlockOverlay(LockProvider lockProvider) {
    final unlockController = TextEditingController();

    return Container(
      color: const Color(0xFF0D1321),
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF111A2B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, size: 40, color: Color(0xFFFF947A)),
              const SizedBox(height: 16),
              Text(
                L10n.tr(context, 'income_is_locked'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                L10n.tr(context, 'enter_passcode_prompt'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: unlockController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  letterSpacing: 8,
                ),
                decoration: _buildInputDecoration("------"),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    final user =
                        Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        ).currentUser;
                    if (user != null) {
                      final success = lockProvider.verifyAndUnlock(
                        unlockController.text,
                      );
                      if (success) {
                        Provider.of<TransactionProvider>(
                          context,
                          listen: false,
                        ).fetchIncome(user['id'] as int);
                      } else {
                        unlockController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              L10n.tr(context, 'incorrect_passcode'),
                            ),
                            backgroundColor: const Color(0xFFEF4444),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB8F4D2),
                    foregroundColor: const Color(0xFF162033),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    L10n.tr(context, 'unlock'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lockProvider = Provider.of<LockProvider>(context);
    final txProvider = Provider.of<TransactionProvider>(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final primaryColor = isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);
    final inputBgColor = isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC);
    final netBalance = txProvider.totalIncome - txProvider.totalExpenses;

    if (lockProvider.lockEnabled && lockProvider.locked) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: Text(
            L10n.tr(context, 'income'),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: cardColor,
          elevation: 0,
        ),
        body: _buildPasscodeUnlockOverlay(lockProvider),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.tr(context, 'personal_spending'),
              style: TextStyle(
                color: subtextColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              L10n.tr(context, 'income'),
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        backgroundColor: cardColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Income & Net Balance Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        L10n.tr(context, 'net_balance'),
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: netBalance < 0
                              ? const Color(0x22FF947A)
                              : const Color(0x2210B981),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          netBalance < 0 ? '-' : '+',
                          style: TextStyle(
                            color: netBalance < 0
                                ? const Color(0xFFFF947A)
                                : const Color(0xFF10B981),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatMoney(netBalance),
                    style: TextStyle(
                      color: netBalance < 0
                          ? const Color(0xFFFF947A)
                          : (isDark
                              ? const Color(0xFFB8F4D2)
                              : const Color(0xFF10B981)),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    netBalance < 0
                        ? L10n.tr(context, 'expenses_exceed_income')
                        : L10n.tr(context, 'income_minus_expenses'),
                    style: TextStyle(
                      color: netBalance < 0
                          ? const Color(0xFFFF947A).withOpacity(0.85)
                          : subtextColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: borderColor, height: 1),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.tr(context, 'total_income'),
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatMoney(txProvider.totalIncome),
                              style: TextStyle(
                                color: textColor,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.tr(context, 'total_expenses'),
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatMoney(txProvider.totalExpenses),
                              style: TextStyle(
                                color: textColor,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Log Income Form Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.tr(context, 'add_income'),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(L10n.tr(context, 'source')),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _sourceController,
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: _buildInputDecoration(""),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Source is required.";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(L10n.tr(context, 'amount_iqd')),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: _buildInputDecoration(""),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Amount is required.";
                        }
                        if (double.tryParse(value) == null ||
                            double.parse(value) <= 0) {
                          return "Enter a valid positive number.";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(L10n.tr(context, 'note')),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _noteController,
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: _buildInputDecoration(""),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(L10n.tr(context, 'received_on')),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: inputBgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('yyyy-MM-dd').format(_selectedDate),
                              style: TextStyle(
                                color: textColor,
                                fontSize: 14,
                              ),
                            ),
                            Icon(
                              Icons.calendar_today,
                              color: primaryColor,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submitIncome,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: isDark ? const Color(0xFF162033) : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          L10n.tr(context, 'save'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Recent Income List Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.tr(context, 'recent_income_entries'),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (txProvider.income.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          L10n.tr(context, 'no_income_entries'),
                          style: TextStyle(
                            color: subtextColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: txProvider.income.length,
                      separatorBuilder:
                          (_, __) => Divider(
                            color: borderColor,
                            height: 16,
                          ),
                      itemBuilder: (context, index) {
                        final inc = txProvider.income[index];
                        final id = inc['id'] as int;
                        final amount = (inc['amount'] as num).toDouble();
                        final note = inc['note'] as String? ?? '';
                        final date = inc['received_on'] as String;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    inc['source'] as String,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    note.isNotEmpty ? "$date · $note" : date,
                                    style: TextStyle(
                                      color: subtextColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "+${_formatMoney(amount)}",
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        size: 16,
                                        color: subtextColor,
                                      ),
                                      onPressed: () => _openEditModal(inc),
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        size: 16,
                                        color: Color(0xFFFF947A),
                                      ),
                                      onPressed: () => _deleteIncome(id),
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      label,
      style: TextStyle(
        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
        fontSize: 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981),
        ),
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

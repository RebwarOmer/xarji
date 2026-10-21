import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/l10n.dart';
import '../widgets/category_badge.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _editFormKey = GlobalKey<FormState>();

  final _itemNameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final _editItemNameController = TextEditingController();
  final _editAmountController = TextEditingController();
  final _editNoteController = TextEditingController();

  String _selectedCategory = 'food_drinks';
  String _editSelectedCategory = 'food_drinks';

  DateTime _selectedDate = DateTime.now();
  DateTime _editSelectedDate = DateTime.now();

  int? _editingExpenseId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider =
          Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser == null) {
        await authProvider.init();
      }
      final user = authProvider.currentUser;
      if (user != null && mounted) {
        Provider.of<TransactionProvider>(
          context,
          listen: false,
        ).fetchExpenses(user['id'] as int);
      }
    });
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _editItemNameController.dispose();
    _editAmountController.dispose();
    _editNoteController.dispose();
    super.dispose();
  }

  String _formatMoney(double value) {
    return Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).formatMoney(value);
  }

  Future<void> _selectDate(BuildContext context, {bool isEdit = false}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isEdit ? _editSelectedDate : _selectedDate,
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
        if (isEdit) {
          _editSelectedDate = picked;
        } else {
          _selectedDate = picked;
        }
      });
    }
  }

  void _submitExpense() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser == null) {
      await authProvider.init();
    }
    final user = authProvider.currentUser;
    if (user == null) return;
    final userId = user['id'] as int;

    final txProvider = Provider.of<TransactionProvider>(context, listen: false);

    final success = await txProvider.addExpense(
      userId: userId,
      itemName: _itemNameController.text.trim(),
      amount: double.parse(_amountController.text),
      category: _selectedCategory,
      note: _noteController.text.trim(),
      spentOn: DateFormat('yyyy-MM-dd').format(_selectedDate),
    );

    if (success && mounted) {
      _itemNameController.clear();
      _amountController.clear();
      _noteController.clear();
      setState(() {
        _selectedDate = DateTime.now();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.tr(context, 'expense_logged'))),
      );
    }
  }

  void _openEditModal(Map<String, dynamic> exp) {
    _editingExpenseId = exp['id'] as int;
    _editItemNameController.text = exp['item_name'] as String;
    _editAmountController.text = (exp['amount'] as num).toString();
    _editNoteController.text = exp['note'] as String? ?? '';
    _editSelectedCategory = exp['category'] as String;
    _editSelectedDate =
        DateTime.tryParse(exp['spent_on'] as String) ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF111A2B),
              title: Text(
                L10n.tr(context, 'edit_expense'),
                style: const TextStyle(color: Colors.white),
              ),
              content: Form(
                key: _editFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel(L10n.tr(context, 'item_name')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _editItemNameController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(""),
                        validator:
                            (val) =>
                                val == null || val.trim().isEmpty
                                    ? "Required"
                                    : null,
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'amount')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _editAmountController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(""),
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val == null || val.isEmpty) return "Required";
                          if (double.tryParse(val) == null ||
                              double.parse(val) <= 0) {
                            return "Must be positive";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'category')),
                      const SizedBox(height: 6),
                      Consumer<TransactionProvider>(
                        builder: (context, txProvider, _) {
                          return _buildCategoryPicker(
                            selectedKey: _editSelectedCategory,
                            categories: txProvider.categories,
                            onSelected: (val) {
                              setModalState(() {
                                _editSelectedCategory = val;
                              });
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'note')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _editNoteController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(""),
                      ),
                      const SizedBox(height: 12),
                      _buildLabel(L10n.tr(context, 'spent_on')),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _editSelectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setModalState(() {
                              _editSelectedDate = picked;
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
                                DateFormat(
                                  'yyyy-MM-dd',
                                ).format(_editSelectedDate),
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
                    if (!_editFormKey.currentState!.validate()) return;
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
                    ).updateExpense(
                      id: _editingExpenseId!,
                      userId: userId,
                      itemName: _editItemNameController.text.trim(),
                      amount: double.parse(_editAmountController.text),
                      category: _editSelectedCategory,
                      note: _editNoteController.text.trim(),
                      spentOn: DateFormat(
                        'yyyy-MM-dd',
                      ).format(_editSelectedDate),
                    );

                    if (success && mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(L10n.tr(context, 'expense_updated')),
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

  void _deleteExpense(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF111A2B),
            title: Text(
              L10n.tr(context, 'delete_expense'),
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
      ).deleteExpense(id, userId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.tr(context, 'expense_deleted'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final primaryColor = isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);
    final inputBgColor = isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC);

    final todayExpenses =
        txProvider.expenses.where((e) => e['spent_on'] == todayStr).toList();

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
              L10n.tr(context, 'expenses'),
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
            // Log a Purchase Form Card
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
                      L10n.tr(context, 'add_expense'),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(L10n.tr(context, 'item_name')),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _itemNameController,
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: _buildInputDecoration(""),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Item name is required.";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(L10n.tr(context, 'amount')),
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
                    _buildLabel(L10n.tr(context, 'category')),
                    const SizedBox(height: 8),
                    _buildCategoryPicker(
                      selectedKey: _selectedCategory,
                      categories: txProvider.categories,
                      onSelected: (val) {
                        setState(() {
                          _selectedCategory = val;
                        });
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
                    _buildLabel(L10n.tr(context, 'spent_on')),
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
                        onPressed: _submitExpense,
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

            // Today's Summary Stat Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111A2B) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.tr(context, 'today'),
                      style: TextStyle(
                        color: subtextColor,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatMoney(txProvider.todayExpenseTotal),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      L10n.tr(context, 'spending_logged_today'),
                      style: TextStyle(
                        color: subtextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Today's Purchases List Section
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
                    L10n.tr(context, 'todays_purchases'),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (todayExpenses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          L10n.tr(context, 'no_purchases_today'),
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
                      itemCount: todayExpenses.length,
                      separatorBuilder:
                          (_, __) => Divider(
                            color: borderColor,
                            height: 16,
                          ),
                      itemBuilder: (context, index) {
                        final exp = todayExpenses[index];
                        final id = exp['id'] as int;
                        final amount = (exp['amount'] as num).toDouble();
                        final note = exp['note'] as String? ?? '';

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exp['item_name'] as String,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      CategoryBadge(
                                        categoryKey: exp['category'] as String,
                                      ),
                                      if (note.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            note,
                                            style: TextStyle(
                                              color: subtextColor,
                                              fontSize: 12,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatMoney(amount),
                                  style: TextStyle(
                                    color: textColor,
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
                                      onPressed: () => _openEditModal(exp),
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        size: 16,
                                        color: Color(0xFFFF947A),
                                      ),
                                      onPressed: () => _deleteExpense(id),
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

  Widget _buildCategoryPicker({
    required String selectedKey,
    required List<Map<String, dynamic>> categories,
    required ValueChanged<String> onSelected,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final primaryColor = isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);
    final inputBg = isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

    String selectedName = L10n.tr(context, selectedKey);
    IconData selectedIcon = Icons.help;

    try {
      final match = categories.firstWhere((c) => c['key'] == selectedKey);
      if (selectedName == selectedKey) {
        selectedName = match['name'] as String;
      }
      selectedIcon = IconData(
        match['icon_code'] as int,
        fontFamily: 'MaterialIcons',
      );
    } catch (_) {}

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: cardColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (context) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.tr(context, 'category'),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 2.2,
                          ),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final key = cat['key'] as String;
                        final name =
                            L10n.tr(context, key) != key
                                ? L10n.tr(context, key)
                                : cat['name'] as String;
                        final icon = IconData(
                          cat['icon_code'] as int,
                          fontFamily: 'MaterialIcons',
                        );
                        final isSelected = key == selectedKey;

                        return InkWell(
                          onTap: () {
                            onSelected(key);
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0))
                                      : inputBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? primaryColor
                                        : borderColor,
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icon,
                                  size: 14,
                                  color:
                                      isSelected
                                          ? primaryColor
                                          : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 11,
                                      fontWeight:
                                          isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(selectedIcon, color: primaryColor, size: 18),
                const SizedBox(width: 10),
                Text(
                  selectedName,
                  style: TextStyle(color: textColor, fontSize: 14),
                ),
              ],
            ),
            Icon(
              Icons.arrow_drop_down,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

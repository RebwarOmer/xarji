import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../providers/debt_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/lock_provider.dart';
import '../utils/l10n.dart';

class QerzScreen extends StatefulWidget {
  const QerzScreen({super.key});

  @override
  State<QerzScreen> createState() => _QerzScreenState();
}

class _QerzScreenState extends State<QerzScreen> {
  String _selectedType = 'all'; // 'all', 'debt', 'finance'
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final auth = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (auth != null) {
      final userId = auth['id'] as int;
      Provider.of<DebtProvider>(context, listen: false).fetchAll(userId);
    }
  }

  String _formatMoney(double value) {
    return Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).formatMoney(value);
  }

  bool _isDueSoon(String? dueDateStr) {
    if (dueDateStr == null || dueDateStr.trim().isEmpty) return false;
    try {
      final dueDate = DateTime.parse(dueDateStr.trim());
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final diff = dueDate.difference(today).inDays;
      return diff <= 7;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context).currentUser;
    final debtProvider = Provider.of<DebtProvider>(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtextColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final primaryColor =
        isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

    final lockProvider = Provider.of<LockProvider>(context);
    final isLocked = lockProvider.lockEnabled && lockProvider.locked;

    if (auth == null) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (isLocked) {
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
                L10n.tr(context, 'qerz_title'),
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
        body: _buildPasscodeUnlockOverlay(
          context,
          lockProvider,
          isDark,
          cardColor,
          textColor,
          subtextColor,
          primaryColor,
        ),
      );
    }

    final userId = auth['id'] as int;
    final debts =
        debtProvider.debts.where((d) {
          if (_selectedType == 'debt') return d['type'] == 'debt';
          if (_selectedType == 'finance') return d['type'] == 'finance';
          return true;
        }).toList();

    final activeDebts = debts.where((d) => d['is_paid_off'] == 0).toList();
    final archivedDebts = debts.where((d) => d['is_paid_off'] == 1).toList();

    final summary = debtProvider.summary;
    final totalRemaining =
        (summary['totalRemaining'] as num?)?.toDouble() ?? 0.0;
    final upcomingCount = (summary['upcomingCount'] as num?)?.toInt() ?? 0;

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
              L10n.tr(context, 'qerz_title'),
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
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle, color: primaryColor, size: 28),
            tooltip: L10n.tr(context, 'add_debt'),
            onPressed: () => _showAddOrEditDebtModal(context, userId: userId),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body:
          debtProvider.isLoading
              ? Center(child: CircularProgressIndicator(color: primaryColor))
              : RefreshIndicator(
                color: primaryColor,
                onRefresh: () async => debtProvider.fetchAll(userId),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary Header Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  L10n.tr(context, 'total_debt'),
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatMoney(totalRemaining),
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (upcomingCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFEF4444,
                                    ).withOpacity(0.4),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: Color(0xFFEF4444),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "$upcomingCount ${L10n.tr(context, 'due_soon_badge')}",
                                      style: const TextStyle(
                                        color: Color(0xFFEF4444),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Filter Tabs (All / Debt / Finance)
                      Row(
                        children: [
                          _buildFilterChip(
                            'all',
                            L10n.tr(context, 'all'),
                            isDark,
                            primaryColor,
                            cardColor,
                            borderColor,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            'debt',
                            L10n.tr(context, 'debt'),
                            isDark,
                            primaryColor,
                            cardColor,
                            borderColor,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            'finance',
                            L10n.tr(context, 'finance'),
                            isDark,
                            primaryColor,
                            cardColor,
                            borderColor,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Active Debts List
                      if (activeDebts.isEmpty && archivedDebts.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 48,
                                color: subtextColor.withOpacity(0.5),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                L10n.tr(context, 'no_debts_yet'),
                                style: TextStyle(
                                  color: subtextColor,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed:
                                    () => _showAddOrEditDebtModal(
                                      context,
                                      userId: userId,
                                    ),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  size: 20,
                                ),
                                label: Text(
                                  L10n.tr(context, 'have_debt_prompt'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor:
                                      isDark
                                          ? const Color(0xFF0F172A)
                                          : Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        ...activeDebts.map(
                          (debt) => _buildDebtCard(
                            context,
                            debt: debt,
                            userId: userId,
                            isDark: isDark,
                            cardColor: cardColor,
                            borderColor: borderColor,
                            textColor: textColor,
                            subtextColor: subtextColor,
                            primaryColor: primaryColor,
                          ),
                        ),

                        // Archived / Paid Off Section
                        if (archivedDebts.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _showArchived = !_showArchived;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: cardColor.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        color: primaryColor,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "${L10n.tr(context, 'archived_debts')} (${archivedDebts.length})",
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Icon(
                                    _showArchived
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: subtextColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_showArchived) ...[
                            const SizedBox(height: 12),
                            ...archivedDebts.map(
                              (debt) => _buildDebtCard(
                                context,
                                debt: debt,
                                userId: userId,
                                isDark: isDark,
                                cardColor: cardColor,
                                borderColor: borderColor,
                                textColor: textColor,
                                subtextColor: subtextColor,
                                primaryColor: primaryColor,
                                isArchived: true,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildFilterChip(
    String key,
    String label,
    bool isDark,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
  ) {
    final isSelected = _selectedType == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedType = key;
        });
      },
      selectedColor: primaryColor,
      backgroundColor: cardColor,
      side: BorderSide(color: isSelected ? primaryColor : borderColor),
      labelStyle: TextStyle(
        color:
            isSelected
                ? (isDark ? const Color(0xFF162033) : Colors.white)
                : (isDark ? Colors.white : const Color(0xFF0F172A)),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
    );
  }

  Widget _buildDebtCard(
    BuildContext context, {
    required Map<String, dynamic> debt,
    required int userId,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subtextColor,
    required Color primaryColor,
    bool isArchived = false,
  }) {
    final id = debt['id'] as int;
    final name = debt['name'] as String;
    final type = debt['type'] as String;
    final totalAmount = (debt['total_amount'] as num).toDouble();
    final remainingBalance = (debt['remaining_balance'] as num).toDouble();
    final monthlyAmount =
        debt['monthly_amount'] != null
            ? (debt['monthly_amount'] as num).toDouble()
            : null;
    final nextDueDate = debt['next_due_date'] as String?;
    final note = debt['note'] as String?;
    final isPaidOff = debt['is_paid_off'] == 1;

    final progress =
        totalAmount > 0
            ? ((totalAmount - remainingBalance) / totalAmount).clamp(0.0, 1.0)
            : 1.0;

    final dueSoon = !isPaidOff && type == 'finance' && _isDueSoon(nextDueDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              dueSoon ? const Color(0xFFEF4444).withOpacity(0.5) : borderColor,
          width: dueSoon ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Name, Type Badge, Popup Menu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            type == 'finance'
                                ? const Color(0xFF3B82F6).withOpacity(0.15)
                                : const Color(0xFF8B5CF6).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        type == 'finance'
                            ? L10n.tr(context, 'finance')
                            : L10n.tr(context, 'debt'),
                        style: TextStyle(
                          color:
                              type == 'finance'
                                  ? const Color(0xFF3B82F6)
                                  : const Color(0xFF8B5CF6),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration:
                              isPaidOff ? TextDecoration.lineThrough : null,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      color: subtextColor,
                      size: 20,
                    ),
                    tooltip: L10n.tr(context, 'edit_debt'),
                    onPressed:
                        () => _showAddOrEditDebtModal(
                          context,
                          userId: userId,
                          existingDebt: debt,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    tooltip: L10n.tr(context, 'delete_debt'),
                    onPressed:
                        () => _confirmDeleteDebt(
                          context,
                          userId: userId,
                          debtId: id,
                        ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Row 2: Amounts & Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.tr(context, 'remaining_balance'),
                    style: TextStyle(color: subtextColor, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatMoney(remainingBalance),
                    style: TextStyle(
                      color: isPaidOff ? primaryColor : textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    L10n.tr(context, 'total_debt'),
                    style: TextStyle(color: subtextColor, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatMoney(totalAmount),
                    style: TextStyle(color: subtextColor, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: borderColor.withOpacity(0.5),
              valueColor: AlwaysStoppedAnimation<Color>(
                isPaidOff ? primaryColor : const Color(0xFF3B82F6),
              ),
            ),
          ),

          // Row 3: Finance Info (Monthly amount & Due date)
          if (type == 'finance' &&
              (monthlyAmount != null || nextDueDate != null)) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (monthlyAmount != null)
                  Text(
                    "${L10n.tr(context, 'monthly_amount')}: ${_formatMoney(monthlyAmount)}",
                    style: TextStyle(color: subtextColor, fontSize: 12),
                  ),
                if (nextDueDate != null && nextDueDate.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          dueSoon
                              ? const Color(0xFFEF4444).withOpacity(0.15)
                              : cardColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color:
                            dueSoon
                                ? const Color(0xFFEF4444).withOpacity(0.5)
                                : borderColor,
                      ),
                    ),
                    child: Text(
                      "${L10n.tr(context, 'next_due_date')}: $nextDueDate",
                      style: TextStyle(
                        color: dueSoon ? const Color(0xFFEF4444) : subtextColor,
                        fontSize: 11,
                        fontWeight:
                            dueSoon ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
              ],
            ),
          ],

          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              note,
              style: TextStyle(
                color: subtextColor,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],

          // Row 4: Log Payment Button
          if (!isPaidOff) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    () => _showLogPaymentModal(
                      context,
                      userId: userId,
                      debt: debt,
                    ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: BorderSide(color: primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(Icons.payment, size: 18),
                label: Text(
                  L10n.tr(context, 'log_payment'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddOrEditDebtModal(
    BuildContext context, {
    required int userId,
    Map<String, dynamic>? existingDebt,
  }) {
    final isEdit = existingDebt != null;
    final nameController = TextEditingController(
      text: isEdit ? existingDebt['name'] as String : '',
    );
    final totalAmountController = TextEditingController(
      text:
          isEdit
              ? (existingDebt['total_amount'] as num).toDouble().toString()
              : '',
    );
    final monthlyAmountController = TextEditingController(
      text:
          isEdit && existingDebt['monthly_amount'] != null
              ? (existingDebt['monthly_amount'] as num).toDouble().toString()
              : '',
    );
    final noteController = TextEditingController(
      text:
          isEdit && existingDebt['note'] != null
              ? existingDebt['note'] as String
              : '',
    );

    String debtType = isEdit ? existingDebt['type'] as String : 'debt';
    String? selectedDueDate =
        isEdit ? existingDebt['next_due_date'] as String? : null;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEdit
                          ? L10n.tr(context, 'edit_debt')
                          : L10n.tr(context, 'add_debt'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Type Toggle
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'debt',
                          label: Text(L10n.tr(context, 'debt')),
                          icon: const Icon(Icons.money_off),
                        ),
                        ButtonSegment(
                          value: 'finance',
                          label: Text(L10n.tr(context, 'finance')),
                          icon: const Icon(Icons.calendar_today),
                        ),
                      ],
                      selected: {debtType},
                      onSelectionChanged: (newSelection) {
                        setModalState(() {
                          debtType = newSelection.first;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: L10n.tr(context, 'debt_name'),
                        border: const OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: totalAmountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: L10n.tr(context, 'total_debt'),
                        border: const OutlineInputBorder(),
                      ),
                    ),

                    if (debtType == 'finance') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: monthlyAmountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: L10n.tr(context, 'monthly_amount'),
                          border: const OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedDueDate != null &&
                                      selectedDueDate!.isNotEmpty
                                  ? "${L10n.tr(context, 'next_due_date')}: $selectedDueDate"
                                  : L10n.tr(context, 'next_due_date'),
                              style: TextStyle(
                                color:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setModalState(() {
                                  selectedDueDate = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(picked);
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_month),
                            label: Text(
                              selectedDueDate != null
                                  ? "Change"
                                  : "Select Date",
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 12),

                    TextField(
                      controller: noteController,
                      decoration: InputDecoration(
                        labelText: L10n.tr(context, 'note'),
                        border: const OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor:
                              isDark ? const Color(0xFF162033) : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          final name = nameController.text.trim();
                          final totalAmount =
                              double.tryParse(
                                totalAmountController.text.trim(),
                              ) ??
                              0.0;
                          final monthlyAmount = double.tryParse(
                            monthlyAmountController.text.trim(),
                          );

                          if (name.isEmpty || totalAmount <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(L10n.tr(context, 'required')),
                              ),
                            );
                            return;
                          }

                          final debtProvider = Provider.of<DebtProvider>(
                            context,
                            listen: false,
                          );

                          final data = <String, dynamic>{
                            'name': name,
                            'type': debtType,
                            'total_amount': totalAmount,
                            'monthly_amount':
                                debtType == 'finance' ? monthlyAmount : null,
                            'next_due_date':
                                debtType == 'finance' ? selectedDueDate : null,
                            'note': noteController.text.trim(),
                          };

                          bool success;
                          if (isEdit) {
                            data['id'] = existingDebt['id'];
                            success = await debtProvider.updateDebt(
                              userId,
                              data,
                            );
                          } else {
                            success = await debtProvider.addDebt(userId, data);
                          }

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEdit ? "Debt updated" : "Debt added",
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        child: Text(
                          isEdit
                              ? L10n.tr(context, 'edit_debt')
                              : L10n.tr(context, 'add_debt'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showLogPaymentModal(
    BuildContext context, {
    required int userId,
    required Map<String, dynamic> debt,
  }) {
    final debtId = debt['id'] as int;
    final type = debt['type'] as String;
    final remainingBalance = (debt['remaining_balance'] as num).toDouble();
    final monthlyAmount =
        debt['monthly_amount'] != null
            ? (debt['monthly_amount'] as num).toDouble()
            : null;

    final defaultPayment =
        (type == 'finance' && monthlyAmount != null && monthlyAmount > 0)
            ? monthlyAmount
            : remainingBalance;

    final amountController = TextEditingController(
      text: defaultPayment.toString(),
    );
    DateTime paidOnDate = DateTime.now();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${L10n.tr(context, 'log_payment')}: ${debt['name']}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: L10n.tr(context, 'payment_amount'),
                      border: const OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Paid on: ${DateFormat('yyyy-MM-dd').format(paidOnDate)}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: paidOnDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setModalState(() {
                              paidOnDate = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: const Text("Change"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor:
                            isDark ? const Color(0xFF162033) : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        final amount =
                            double.tryParse(amountController.text.trim()) ??
                            0.0;
                        if (amount <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                L10n.tr(context, 'must_be_positive'),
                              ),
                            ),
                          );
                          return;
                        }

                        final paidOnStr = DateFormat(
                          'yyyy-MM-dd',
                        ).format(paidOnDate);

                        // For Finance entries, prompt for new due date first!
                        if (type == 'finance') {
                          Navigator.pop(ctx); // Close payment amount modal
                          _promptFinanceNextDueDate(
                            context,
                            userId: userId,
                            debtId: debtId,
                            amount: amount,
                            paidOnStr: paidOnStr,
                          );
                        } else {
                          // Plain Debt payment
                          final debtProvider = Provider.of<DebtProvider>(
                            context,
                            listen: false,
                          );
                          final txProvider = Provider.of<TransactionProvider>(
                            context,
                            listen: false,
                          );

                          final success = await debtProvider.logPayment(
                            userId: userId,
                            debtId: debtId,
                            amount: amount,
                            paidOn: paidOnStr,
                            txProvider: txProvider,
                          );

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Payment logged!"),
                                ),
                              );
                            }
                          }
                        }
                      },
                      child: Text(
                        L10n.tr(context, 'log_payment'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _promptFinanceNextDueDate(
    BuildContext context, {
    required int userId,
    required int debtId,
    required double amount,
    required String paidOnStr,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text(L10n.tr(context, 'due_date_prompt')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF3B82F6),
                ),
                title: Text(L10n.tr(context, 'one_month_later')),
                subtitle: Text(
                  DateFormat(
                    'yyyy-MM-dd',
                  ).format(DateTime.now().add(const Duration(days: 30))),
                ),
                onTap: () async {
                  Navigator.pop(dialogCtx);
                  final nextDueDateStr = DateFormat(
                    'yyyy-MM-dd',
                  ).format(DateTime.now().add(const Duration(days: 30)));
                  await _executeLogPayment(
                    context,
                    userId: userId,
                    debtId: debtId,
                    amount: amount,
                    paidOnStr: paidOnStr,
                    nextDueDate: nextDueDateStr,
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.edit_calendar, color: primaryColor),
                title: Text(L10n.tr(context, 'custom_date')),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: dialogCtx,
                    initialDate: DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null && dialogCtx.mounted && context.mounted) {
                    Navigator.pop(dialogCtx);
                    final customDueDateStr = DateFormat(
                      'yyyy-MM-dd',
                    ).format(picked);
                    await _executeLogPayment(
                      context,
                      userId: userId,
                      debtId: debtId,
                      amount: amount,
                      paidOnStr: paidOnStr,
                      nextDueDate: customDueDateStr,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _executeLogPayment(
    BuildContext context, {
    required int userId,
    required int debtId,
    required double amount,
    required String paidOnStr,
    String? nextDueDate,
  }) async {
    final debtProvider = Provider.of<DebtProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);

    final success = await debtProvider.logPayment(
      userId: userId,
      debtId: debtId,
      amount: amount,
      paidOn: paidOnStr,
      nextDueDate: nextDueDate,
      txProvider: txProvider,
    );

    if (context.mounted && success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Finance payment logged!")));
    }
  }

  void _confirmDeleteDebt(
    BuildContext context, {
    required int userId,
    required int debtId,
  }) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Theme.of(context).cardColor,
            title: Text(L10n.tr(context, 'delete_debt')),
            content: Text(L10n.tr(context, 'delete_confirm')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(L10n.tr(context, 'clear_filters')),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final debtProvider = Provider.of<DebtProvider>(
                    context,
                    listen: false,
                  );
                  await debtProvider.deleteDebt(userId, debtId);
                },
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildPasscodeUnlockOverlay(
    BuildContext context,
    LockProvider lockProvider,
    bool isDark,
    Color cardColor,
    Color textColor,
    Color subtextColor,
    Color primaryColor,
  ) {
    final unlockController = TextEditingController();

    return Container(
      color: isDark ? const Color(0xFF0D1321) : const Color(0xFFF1F5F9),
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, size: 40, color: Color(0xFFFF947A)),
              const SizedBox(height: 16),
              Text(
                L10n.tr(context, 'qerz_is_locked'),
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                L10n.tr(context, 'enter_passcode_prompt_qerz'),
                textAlign: TextAlign.center,
                style: TextStyle(color: subtextColor, fontSize: 13),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: unlockController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  letterSpacing: 8,
                ),
                decoration: InputDecoration(
                  counterText: "",
                  hintText: "------",
                  hintStyle: TextStyle(color: subtextColor.withOpacity(0.5)),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
                        Provider.of<DebtProvider>(
                          context,
                          listen: false,
                        ).fetchAll(user['id'] as int);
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
                    backgroundColor: primaryColor,
                    foregroundColor:
                        isDark ? const Color(0xFF162033) : Colors.white,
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
}

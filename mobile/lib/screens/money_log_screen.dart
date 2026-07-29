import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/l10n.dart';
import '../widgets/category_badge.dart';

class MoneyLogScreen extends StatefulWidget {
  const MoneyLogScreen({super.key});

  @override
  State<MoneyLogScreen> createState() => _MoneyLogScreenState();
}

class _MoneyLogScreenState extends State<MoneyLogScreen> {
  final _searchController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedCategory = '';
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLogPage(offset: 0);
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadLogPage({required int offset}) {
    final auth = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (auth == null) return;
    final userId = auth['id'] as int;

    final startStr =
        _startDate != null
            ? DateFormat('yyyy-MM-dd').format(_startDate!)
            : null;
    final endStr =
        _endDate != null ? DateFormat('yyyy-MM-dd').format(_endDate!) : null;
    final search =
        _searchController.text.trim().isNotEmpty
            ? _searchController.text.trim()
            : null;

    Provider.of<TransactionProvider>(context, listen: false).fetchLogPage(
      userId,
      offset: offset,
      limit: 30,
      search: search,
      category: _selectedCategory,
      startDate: startStr,
      endDate: endStr,
    );
  }

  String _formatMoney(double value) {
    return Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).formatMoney(value);
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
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
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
      _loadLogPage(offset: 0);
    }
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedCategory = '';
      _searchController.clear();
    });
    _loadLogPage(offset: 0);
  }

  void _onSearchChanged(String val) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _loadLogPage(offset: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.currentUser != null
        ? authProvider.currentUser!['id'] as int
        : 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final primaryColor = isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

    final filterCategories = [
      {'key': '', 'name': L10n.tr(context, 'all')},
      {'key': 'income', 'name': L10n.tr(context, 'income')},
      ...txProvider.categories.map(
        (c) => {'key': c['key'] as String, 'name': c['name'] as String},
      ),
    ];

    final entries = txProvider.logEntries;
    final hasMore = txProvider.hasMoreLogEntries;
    final isLoading = txProvider.isLogLoading;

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
              L10n.tr(context, 'money_log'),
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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildFilterDatePicker(
                        L10n.tr(context, 'start_date'),
                        _startDate,
                        () => _selectDate(context, true),
                      ),
                      const SizedBox(width: 12),
                      _buildFilterDatePicker(
                        L10n.tr(context, 'end_date'),
                        _endDate,
                        () => _selectDate(context, false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.tr(context, 'type'),
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: _selectedCategory,
                              dropdownColor: cardColor,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 13,
                              ),
                              decoration: _buildFilterInputDecoration(),
                              items:
                                  filterCategories.map((cat) {
                                    return DropdownMenuItem<String>(
                                      value: cat['key'],
                                      child: Text(cat['name']!),
                                    );
                                  }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedCategory = val;
                                  });
                                  _loadLogPage(offset: 0);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.tr(context, 'search'),
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _searchController,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 13,
                              ),
                              decoration: _buildFilterInputDecoration(
                                hint: L10n.tr(context, 'search'),
                              ),
                              onChanged: _onSearchChanged,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: _clearFilters,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: subtextColor,
                          side: BorderSide(color: borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: Text(L10n.tr(context, 'clear_filters')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<double>(
              future: txProvider.getTodayExpenseTotal(userId),
              builder: (context, snapshot) {
                final todayTotal = snapshot.data ?? 0.0;
                return Container(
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
                          _formatMoney(todayTotal),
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
                );
              },
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Container(
                      color: isDark ? const Color(0x80090D16) : const Color(0xFFF1F5F9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              L10n.tr(context, 'entry'),
                              style: TextStyle(
                                color: subtextColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              L10n.tr(context, 'amount'),
                              style: TextStyle(
                                color: subtextColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              L10n.tr(context, 'type'),
                              style: TextStyle(
                                color: subtextColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (entries.isEmpty && !isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Center(
                          child: Text(
                            L10n.tr(context, 'no_matching_entries'),
                            style: TextStyle(
                              color: subtextColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: entries.length,
                        separatorBuilder:
                            (_, __) => Divider(
                              color: borderColor,
                              height: 1,
                            ),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final isIncome = entry['type'] == 'income';
                          final date = entry['date'] as String;
                          final amount = (entry['amount'] as num).toDouble();
                          final note = entry['note'] as String;

                          return Container(
                            color:
                                isIncome
                                    ? (isDark ? const Color(0x0F10B981) : const Color(0x1A10B981))
                                    : (isDark ? const Color(0x080F172A) : Colors.transparent),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry['label'] as String,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        note.isNotEmpty
                                            ? "$date · $note"
                                            : date,
                                        style: TextStyle(
                                          color: subtextColor,
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    "${isIncome ? '+' : '-'}${_formatMoney(amount)}",
                                    style: TextStyle(
                                      color:
                                          isIncome
                                              ? primaryColor
                                              : textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child:
                                        isIncome
                                            ? Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                  0xFF10B981,
                                                ).withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                L10n.tr(context, 'income'),
                                                style: TextStyle(
                                                  color: primaryColor,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            )
                                            : CategoryBadge(
                                              categoryKey:
                                                  entry['category'] as String,
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (hasMore)
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed:
                                  isLoading
                                      ? null
                                      : () => _loadLogPage(
                                        offset: entries.length,
                                      ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: borderColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child:
                                  isLoading
                                      ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: primaryColor,
                                        ),
                                      )
                                      : Text(
                                        L10n.tr(context, 'load_more'),
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDatePicker(
    String label,
    DateTime? date,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtextColor = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final inputBg = isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    final primaryColor = isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: subtextColor, fontSize: 12),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    date != null
                        ? DateFormat('yyyy-MM-dd').format(date)
                        : "Any",
                    style: TextStyle(
                      color:
                          date != null ? textColor : (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8)),
                      fontSize: 13,
                    ),
                  ),
                  Icon(
                    Icons.calendar_today,
                    color: primaryColor,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildFilterInputDecoration({String? hint}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
        fontSize: 13,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/lock_provider.dart';
import '../providers/debt_provider.dart';
import '../utils/l10n.dart';
import '../widgets/custom_charts.dart';
import '../widgets/category_badge.dart';
import 'qerz_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _range = 'week'; // 'week', 'month', 'custom'
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();

  // Fetched SQL Dashboard metrics
  Map<String, dynamic> _summary = {
    'total': 0.0,
    'count': 0,
    'daily_average': 0.0,
    'active_days': 0,
  };
  List<Map<String, dynamic>> _bars = [];
  List<Map<String, dynamic>> _donutSlices = [];
  List<Map<String, dynamic>> _topItems = [];
  Map<String, dynamic> _insights = {};
  List<Map<String, dynamic>> _breakdown = [];
  bool _isDashboardLoading = false;
  int _lastDataVersion = -1;

  @override
  void initState() {
    super.initState();
    _updateDates();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboardData();
    });
  }

  void _updateDates() {
    final now = DateTime.now();
    if (_range == 'week') {
      final weekday = now.weekday;
      _start = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: weekday - 1));
      _end = _start.add(const Duration(days: 6));
    } else if (_range == 'month') {
      _start = DateTime(now.year, now.month, 1);
      _end = DateTime(now.year, now.month + 1, 0);
    }
  }

  Future<void> _loadDashboardData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (auth == null) return;
    final userId = auth['id'] as int;
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);

    setState(() => _isDashboardLoading = true);

    final summary = await txProvider.getSummary(userId, _start, _end);
    final bars = await txProvider.getDailySpendingBars(userId, _start, _end);
    final slices = await txProvider.getDonutSlices(userId, _start, _end);
    final topItems = await txProvider.getTopItems(userId, _start, _end);
    final insights = await txProvider.getInsights(userId, _start, _end);
    final breakdown = await txProvider.getCategoryBreakdown(
      userId,
      _start,
      _end,
    );

    if (mounted) {
      setState(() {
        _summary = summary;
        _bars = bars;
        _donutSlices = slices;
        _topItems = topItems;
        _insights = insights;
        _breakdown = breakdown;
        _isDashboardLoading = false;
      });
    }
  }

  String _formatMoney(double value) {
    return Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).formatMoney(value);
  }

  Future<void> _selectCustomDateRange() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: _start, end: _end),
      builder: (context, child) {
        return Theme(
          data:
              isDark
                  ? ThemeData.dark().copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: Color(0xFFB8F4D2),
                      onPrimary: Color(0xFF162033),
                      surface: Color(0xFF111A2B),
                      onSurface: Colors.white,
                    ),
                    dialogBackgroundColor: const Color(0xFF0D1321),
                  )
                  : ThemeData.light().copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: Color(0xFF10B981),
                      onPrimary: Colors.white,
                      surface: Colors.white,
                      onSurface: Color(0xFF0F172A),
                    ),
                  ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _range = 'custom';
        _start = picked.start;
        _end = picked.end;
      });
      _loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context).currentUser;
    final txProvider = Provider.of<TransactionProvider>(context);
    Provider.of<SettingsProvider>(context);
    final lockProvider = Provider.of<LockProvider>(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtextColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final userId = auth != null ? auth['id'] as int : 0;
    final isIncomeLocked = lockProvider.lockEnabled && lockProvider.locked;

    // Reactively refresh dashboard data whenever transactions change
    if (_lastDataVersion != txProvider.dataVersion) {
      _lastDataVersion = txProvider.dataVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadDashboardData();
      });
    }

    // Sync lock status with TransactionProvider quietly without showing banner
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (txProvider.incomeLocked != isIncomeLocked) {
        txProvider.setIncomeLocked(isIncomeLocked, userId);
        _loadDashboardData();
      }
    });

    if ((txProvider.isLoading || _isDashboardLoading) &&
        _summary['count'] == 0 &&
        _summary['total'] == 0.0) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: CircularProgressIndicator(
            color: isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981),
          ),
        ),
      );
    }

    final startStr = DateFormat('yyyy-MM-dd').format(_start);
    final endStr = DateFormat('yyyy-MM-dd').format(_end);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/logo.png',
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              L10n.tr(context, 'dashboard'),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Text(
                auth != null ? (auth['name'] as String) : '',
                style: TextStyle(color: subtextColor, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeframe Selector Row
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildRangeButton(
                  'week',
                  L10n.tr(context, 'this_week'),
                  isDark,
                  cardColor,
                  borderColor,
                ),
                _buildRangeButton(
                  'month',
                  L10n.tr(context, 'this_month'),
                  isDark,
                  cardColor,
                  borderColor,
                ),
                _buildRangeButton(
                  'custom',
                  L10n.tr(context, 'custom_range'),
                  isDark,
                  cardColor,
                  borderColor,
                ),
              ],
            ),

            // Custom Date Inputs if Range is Custom
            if (_range == 'custom') ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: _selectCustomDateRange,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color:
                            isDark
                                ? const Color(0xFFB8F4D2)
                                : const Color(0xFF10B981),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "$startStr to $endStr",
                        style: TextStyle(color: textColor, fontSize: 14),
                      ),
                      const Spacer(),
                      Icon(Icons.edit, color: subtextColor, size: 14),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Summary Grid (4 Metrics)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _buildSummaryCard(
                  L10n.tr(context, 'spent'),
                  _formatMoney(_summary['total']),
                  cardColor,
                  borderColor,
                  textColor,
                  subtextColor,
                ),
                _buildSummaryCard(
                  L10n.tr(context, 'purchases'),
                  _summary['count'].toString(),
                  cardColor,
                  borderColor,
                  textColor,
                  subtextColor,
                ),
                _buildSummaryCard(
                  L10n.tr(context, 'daily_average'),
                  _formatMoney(_summary['daily_average']),
                  cardColor,
                  borderColor,
                  textColor,
                  subtextColor,
                ),
                _buildSummaryCard(
                  L10n.tr(context, 'active_days'),
                  _summary['active_days'].toString(),
                  cardColor,
                  borderColor,
                  textColor,
                  subtextColor,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Qerz Summary Card
            Consumer<DebtProvider>(
              builder: (context, debtProvider, _) {
                final debtSummary = debtProvider.summary;
                final totalRemaining =
                    (debtSummary['totalRemaining'] as num?)?.toDouble() ?? 0.0;
                final upcomingCount =
                    (debtSummary['upcomingCount'] as num?)?.toInt() ?? 0;

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QerzScreen()),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    isDark
                                        ? const Color(
                                          0xFFB8F4D2,
                                        ).withOpacity(0.15)
                                        : const Color(
                                          0xFF10B981,
                                        ).withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_outlined,
                                color:
                                    isDark
                                        ? const Color(0xFFB8F4D2)
                                        : const Color(0xFF10B981),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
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
                                const SizedBox(height: 2),
                                Text(
                                  _formatMoney(totalRemaining),
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            if (upcomingCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFEF4444,
                                    ).withOpacity(0.4),
                                  ),
                                ),
                                child: Text(
                                  "$upcomingCount ${L10n.tr(context, 'due_soon_badge')}",
                                  style: const TextStyle(
                                    color: Color(0xFFEF4444),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            Icon(Icons.chevron_right, color: subtextColor),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Daily Spending Card
            _buildSectionCard(
              title: L10n.tr(context, 'daily_spending'),
              subtitle: "$startStr to $endStr",
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subtextColor: subtextColor,
              child: DailySpendingChart(bars: _bars, formatMoney: _formatMoney),
            ),

            const SizedBox(height: 20),

            // Donut Chart Card
            _buildSectionCard(
              title: L10n.tr(context, 'where_money_went'),
              subtitle: L10n.tr(context, 'breakdown_by_item'),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subtextColor: subtextColor,
              child: SpendingDonutChart(
                slices: _donutSlices,
                totalAmount: _summary['total'] as double,
                formatMoney: _formatMoney,
              ),
            ),

            const SizedBox(height: 20),

            // Top Items Section
            _buildSectionCard(
              title: L10n.tr(context, 'top_items'),
              subtitle: L10n.tr(context, 'most_expensive_purchases'),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subtextColor: subtextColor,
              child:
                  _topItems.isEmpty
                      ? Text(
                        L10n.tr(context, 'no_spending_range'),
                        style: TextStyle(color: subtextColor, fontSize: 14),
                      )
                      : Column(
                        children:
                            _topItems.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'] as String,
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "${item['count']} ${L10n.tr(context, 'purchases_count')}",
                                          style: TextStyle(
                                            color: subtextColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      _formatMoney(item['total'] as double),
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                      ),
            ),

            const SizedBox(height: 20),

            // Spending Insights Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF17233A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.tr(context, 'spending_insights'),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_insights.isEmpty)
                    Text(
                      L10n.tr(context, 'unlock_insights_prompt'),
                      style: TextStyle(color: subtextColor, fontSize: 14),
                    )
                  else ...[
                    if (_insights['largest_purchase'] != null) ...[
                      Text(
                        L10n.tr(context, 'largest_purchase'),
                        style: TextStyle(color: subtextColor, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${_insights['largest_purchase']['item']} · ${_formatMoney(_insights['largest_purchase']['amount'])}",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _insights['largest_purchase']['date'] as String,
                        style: TextStyle(color: subtextColor, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_insights['most_frequent'] != null) ...[
                      Text(
                        L10n.tr(context, 'most_frequent_item'),
                        style: TextStyle(color: subtextColor, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _insights['most_frequent']['item'] as String,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${L10n.tr(context, 'bought')} ${_insights['most_frequent']['count']} ${L10n.tr(context, 'times')}",
                        style: TextStyle(color: subtextColor, fontSize: 12),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Category Breakdown Section
            _buildSectionCard(
              title: L10n.tr(context, 'category_breakdown'),
              subtitle: L10n.tr(context, 'expenses_by_category'),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subtextColor: subtextColor,
              child:
                  _breakdown.isEmpty
                      ? Text(
                        L10n.tr(context, 'no_category_data'),
                        style: TextStyle(color: subtextColor, fontSize: 14),
                      )
                      : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            _breakdown.map((item) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isDark
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CategoryBadge(
                                      categoryKey: item['name'] as String,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatMoney(item['total'] as double),
                                      style: TextStyle(
                                        color: subtextColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                      ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeButton(
    String rangeKey,
    String label,
    bool isDark,
    Color cardColor,
    Color borderColor,
  ) {
    final isSelected = _range == rangeKey;
    final activeBg = isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);
    final activeFg = isDark ? const Color(0xFF162033) : Colors.white;
    final inactiveFg =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

    return GestureDetector(
      onTap: () {
        setState(() {
          _range = rangeKey;
          _updateDates();
        });
        _loadDashboardData();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : cardColor,
          borderRadius: BorderRadius.circular(100),
          border: isSelected ? null : Border.all(color: borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeFg : inactiveFg,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subtextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(color: subtextColor, fontSize: 12)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subtextColor,
    required Widget child,
  }) {
    return Container(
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
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: subtextColor, fontSize: 12)),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

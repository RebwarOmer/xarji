import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/lock_provider.dart';
import '../providers/debt_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/l10n.dart';

import 'dashboard_screen.dart';
import 'expenses_screen.dart';
import 'qerz_screen.dart';
import 'money_log_screen.dart';
import 'income_screen.dart';
import 'settings_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 1;

  final List<Widget> _screens = const [
    DashboardScreen(),
    ExpensesScreen(),
    MoneyLogScreen(),
    QerzScreen(),
    IncomeScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initData();
    });
  }

  Future<void> _initData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    await Future.wait([settingsProvider.init(), authProvider.init()]);
    if (mounted) {
      const userId = 1;
      Provider.of<TransactionProvider>(context, listen: false).fetchAll(userId);
      Provider.of<LockProvider>(context, listen: false).init(userId);
      Provider.of<DebtProvider>(context, listen: false).fetchAll(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBgColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final selectedColor =
        isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);
    final unselectedColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: borderColor, width: 1.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            // Lock qerz tab (index 3) or income tab (index 4) if leaving them
            if ((_currentIndex == 3 && index != 3) ||
                (_currentIndex == 4 && index != 4)) {
              Provider.of<LockProvider>(context, listen: false).lock();
            }
            if (index == 0) {
              Provider.of<TransactionProvider>(
                context,
                listen: false,
              ).notifyDataChanged();
            }
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: navBgColor,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard, size: 20),
              label: L10n.tr(context, 'dashboard'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_bag, size: 20),
              label: L10n.tr(context, 'expenses'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book, size: 20),
              label: L10n.tr(context, 'money_log'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
              label: L10n.tr(context, 'qerz'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.arrow_outward, size: 20),
              label: L10n.tr(context, 'income'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings, size: 20),
              label: L10n.tr(context, 'settings'),
            ),
          ],
        ),
      ),
    );
  }
}

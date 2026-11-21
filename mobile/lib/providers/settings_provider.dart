import 'package:flutter/material.dart';
import '../services/database_helper.dart';

class SettingsProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  String _currency = 'IQD'; // Default currency is IQD
  String _language = 'ku'; // Default language is Kurdish Sorani

  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;
  String get language => _language;

  Future<void> init() async {
    final saved = await DatabaseHelper.instance.getAppSettings();
    if (saved.containsKey('currency')) {
      _currency = saved['currency']!.toUpperCase();
    }
    if (saved.containsKey('language')) {
      _language = saved['language']!;
    }
    if (saved.containsKey('theme_mode')) {
      switch (saved['theme_mode']) {
        case 'light':
          _themeMode = ThemeMode.light;
          break;
        case 'system':
          _themeMode = ThemeMode.system;
          break;
        case 'dark':
        default:
          _themeMode = ThemeMode.dark;
          break;
      }
    }
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    final modeStr =
        mode == ThemeMode.light
            ? 'light'
            : (mode == ThemeMode.system ? 'system' : 'dark');
    DatabaseHelper.instance.setAppSetting('theme_mode', modeStr);
    notifyListeners();
  }

  void setCurrency(String curr) {
    _currency = curr.toUpperCase();
    DatabaseHelper.instance.setAppSetting('currency', _currency);
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    DatabaseHelper.instance.setAppSetting('language', _language);
    notifyListeners();
  }

  // Reactive formatting utility based on selected currency
  String formatMoney(double amount) {
    final isNegative = amount < 0;
    final absAmount = amount.abs();
    final sign = isNegative ? '-' : '';

    switch (_currency) {
      case 'USD':
        return '$sign\$${absAmount.toStringAsFixed(2)}';
      case 'EUR':
        return '$sign€${absAmount.toStringAsFixed(2)}';
      case 'IQD':
      default:
        return '$sign${_formatNumber(absAmount.round())} IQD';
    }
  }

  String _formatNumber(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
      count++;
    }
    return buffer.toString().split('').reversed.join('');
  }
}

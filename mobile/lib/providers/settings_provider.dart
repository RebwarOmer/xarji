import 'package:flutter/material.dart';

class SettingsProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  String _currency = 'IQD'; // Default currency is IQD
  String _language = 'ku'; // Default language is Kurdish Sorani

  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;
  String get language => _language;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setCurrency(String curr) {
    _currency = curr.toUpperCase();
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }

  // Reactive formatting utility based on selected currency
  String formatMoney(double amount) {
    switch (_currency) {
      case 'USD':
        return '\$${amount.toStringAsFixed(2)}';
      case 'EUR':
        return '€${amount.toStringAsFixed(2)}';
      case 'IQD':
      default:
        return '${_formatNumber(amount.round())} IQD';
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

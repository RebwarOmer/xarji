import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/l10n.dart';

class CategoryBadge extends StatelessWidget {
  final String categoryKey;
  final double fontSize;
  final double iconSize;
  final EdgeInsets padding;

  const CategoryBadge({
    super.key,
    required this.categoryKey,
    this.fontSize = 12,
    this.iconSize = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final categories = transactionProvider.categories;

    String name = L10n.tr(context, categoryKey);
    IconData icon = Icons.help;

    try {
      final match = categories.firstWhere((c) => c['key'] == categoryKey);
      if (name == categoryKey) {
        name = match['name'] as String;
      }
      // ignore: non_const_argument_for_const_parameter
      icon = IconData(match['icon_code'] as int, fontFamily: 'MaterialIcons');
    } catch (_) {
      final Map<String, IconData> legacyIcons = {
        'food_drinks': Icons.local_dining,
        'transportation': Icons.directions_car,
        'housing': Icons.home,
        'bills_utilities': Icons.receipt_long,
        'entertainment': Icons.music_note,
        'shopping': Icons.shopping_bag,
        'health': Icons.favorite,
        'education': Icons.menu_book,
        'travel': Icons.flight,
        'work': Icons.work,
        'gifts': Icons.card_giftcard,
        'other': Icons.help,
      };
      final fallbackIcon = legacyIcons[categoryKey];
      if (fallbackIcon != null) {
        icon = fallbackIcon;
      }
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: const Color(0xFFE2E8F0)),
          const SizedBox(width: 6),
          Text(
            name,
            style: TextStyle(
              color: const Color(0xFFE2E8F0),
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'dart:math';

// Custom painted Donut Chart
class SpendingDonutChart extends StatelessWidget {
  final List<Map<String, dynamic>> slices;
  final double totalAmount;
  final String Function(double) formatMoney;

  const SpendingDonutChart({
    super.key,
    required this.slices,
    required this.totalAmount,
    required this.formatMoney,
  });

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            "No spending in this range.",
            style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 160,
          width: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(160, 160),
                painter: _DonutPainter(slices: slices),
              ),
              // Center Text Overlay
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Total",
                    style: TextStyle(
                      color: Color(0xFF94A3B8), // slate-400
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      formatMoney(totalAmount),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Legend List
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: slices.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final slice = slices[index];
            final colorHex = slice['color'] as String;
            final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      slice['label'] as String,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1), // slate-300
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Text(
                  "${slice['percent']}%",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<Map<String, dynamic>> slices;

  _DonutPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius =
        min(size.width, size.height) / 2 -
        12; // leaving margin for stroke thickness
    const strokeWidth = 20.0;

    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..isAntiAlias = true;

    double startAngle = -pi / 2; // start from top (12 o'clock)

    for (final slice in slices) {
      final percent = slice['percent'] as num;
      final sweepAngle = (percent / 100.0) * 2 * pi;
      final colorHex = slice['color'] as String;
      final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

      paint.color = color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.slices != slices;
  }
}

// Custom animated Bar Chart for Daily Spending
class DailySpendingChart extends StatelessWidget {
  final List<Map<String, dynamic>> bars;
  final String Function(double) formatMoney;

  const DailySpendingChart({
    super.key,
    required this.bars,
    required this.formatMoney,
  });

  @override
  Widget build(BuildContext context) {
    if (bars.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Text(
            "No spending in this range.",
            style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const double chartHeight = 120.0;
        final bool isLargeRange = bars.length > 10;

        return Column(
          children: [
            SizedBox(
              height: chartHeight + 30,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children:
                        bars.map((bar) {
                          final amount = (bar['amount'] as num).toDouble();
                          final height = bar['height'] as double;
                          final label = bar['label'] as String;

                          return Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isLargeRange ? 6.0 : 2.0,
                            ),
                            child: Tooltip(
                              message: "${bar['label']}: ${formatMoney(amount)}",
                              triggerMode: TooltipTriggerMode.tap,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: isLargeRange
                                        ? 16.0
                                        : max(
                                          12.0,
                                          (constraints.maxWidth - 20) /
                                              (bars.length * 1.5),
                                        ),
                                    height: max(4.0, height),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFB8F4D2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    label,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ),
            ),
            const Divider(color: Color(0xFF334155), height: 1),
          ],
        );
      },
    );
  }
}

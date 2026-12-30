import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../utils/formatters.dart';

class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({
    super.key,
    required this.summaries,
    required this.total,
    required this.currencySymbol,
    required this.selectedCategoryId,
    required this.onSelectCategory,
    required this.centerLabel,
  });

  final List<CategorySummary> summaries;
  final double total;
  final String currencySymbol;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelectCategory;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = summaries
        .where((s) => s.category.id == selectedCategoryId)
        .firstOrNull;

    return SizedBox(
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          GestureDetector(
            onTapUp: (details) {
              if (summaries.isEmpty || total <= 0) return;
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              final center = Offset(box.size.width / 2, box.size.height / 2);
              final delta = details.localPosition - center;
              final dist = delta.distance;
              if (dist < 48 || dist > 105) {
                onSelectCategory(null);
                return;
              }
              var angle = math.atan2(delta.dy, delta.dx) + math.pi / 2;
              if (angle < 0) angle += 2 * math.pi;
              double cursor = 0;
              for (final s in summaries) {
                final sweep = (s.amount / total) * 2 * math.pi;
                if (angle >= cursor && angle <= cursor + sweep) {
                  onSelectCategory(
                    selectedCategoryId == s.category.id ? null : s.category.id,
                  );
                  return;
                }
                cursor += sweep;
              }
            },
            child: CustomPaint(
              size: const Size(220, 220),
              painter: _DonutPainter(
                summaries: summaries,
                total: total,
                selectedCategoryId: selectedCategoryId,
                emptyColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          SizedBox(
            width: 112,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selected != null ? selected.category.name : centerLabel,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppFormatters.compactCurrency(
                    selected?.amount ?? total,
                    symbol: currencySymbol,
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (selected != null)
                  Text(
                    AppFormatters.percent(selected.percentage),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Color(selected.category.colorValue),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.summaries,
    required this.total,
    required this.selectedCategoryId,
    required this.emptyColor,
  });

  final List<CategorySummary> summaries;
  final double total;
  final String? selectedCategoryId;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2 - 14;

    if (summaries.isEmpty || total <= 0) {
      final paint = Paint()
        ..color = emptyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28;
      canvas.drawCircle(center, baseRadius, paint);
      return;
    }

    double startAngle = -math.pi / 2;
    const gap = 0.025;

    for (final s in summaries) {
      final fraction = s.amount / total;
      final fullSweep = fraction * 2 * math.pi;
      final sweep = summaries.length > 1
          ? math.max(0.02, fullSweep - gap)
          : fullSweep;
      final isSelected = selectedCategoryId == s.category.id;
      final isDimmed = selectedCategoryId != null && !isSelected;

      final paint = Paint()
        ..color = Color(s.category.colorValue).withValues(
          alpha: isDimmed ? 0.35 : 1.0,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 34 : 28
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: baseRadius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.summaries != summaries ||
        oldDelegate.total != total ||
        oldDelegate.selectedCategoryId != selectedCategoryId;
  }
}

class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.trends,
    required this.currencySymbol,
  });

  final List<MonthlyTrend> trends;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    double maxVal = 0;
    for (final t in trends) {
      if (t.income > maxVal) maxVal = t.income;
      if (t.expense > maxVal) maxVal = t.expense;
    }
    if (maxVal <= 0) maxVal = 1;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _LegendDot(color: const Color(0xFF2E7D32), label: 'Ingresos'),
            const SizedBox(width: 16),
            _LegendDot(color: const Color(0xFFC62828), label: 'Gastos'),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: trends.map((t) {
              final incRatio = (t.income / maxVal).clamp(0.0, 1.0);
              final expRatio = (t.expense / maxVal).clamp(0.0, 1.0);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _BarColumn(
                              ratio: incRatio,
                              color: const Color(0xFF2E7D32),
                              tooltip:
                                  'Ingresos: ${AppFormatters.currency(t.income, symbol: currencySymbol)}',
                            ),
                            const SizedBox(width: 4),
                            _BarColumn(
                              ratio: expRatio,
                              color: const Color(0xFFC62828),
                              tooltip:
                                  'Gastos: ${AppFormatters.currency(t.expense, symbol: currencySymbol)}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppFormatters.shortMonthOnly(t.month),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.ratio,
    required this.color,
    required this.tooltip,
  });

  final double ratio;
  final Color color;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxH = constraints.maxHeight;
          final barH = ratio <= 0 ? 3.0 : math.max(6.0, maxH * ratio);
          return Container(
            width: 12,
            height: barH,
            decoration: BoxDecoration(
              color: ratio <= 0 ? color.withValues(alpha: 0.18) : color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../state/finance_controller.dart';
import '../utils/formatters.dart';

class MonthSelectorBar extends StatelessWidget {
  const MonthSelectorBar({super.key, required this.controller});

  final FinanceController controller;

  Future<void> _pickMonth(BuildContext context) async {
    int selectedYear = controller.selectedMonth.year;
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(() => selectedYear--),
                  ),
                  Text('$selectedYear'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setState(() => selectedYear++),
                  ),
                ],
              ),
              content: SizedBox(
                width: 300,
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.0,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final m = DateTime(selectedYear, index + 1, 1);
                    final isCurrent =
                        m.year == controller.selectedMonth.year &&
                        m.month == controller.selectedMonth.month;
                    return isCurrent
                        ? FilledButton(
                            onPressed: () => Navigator.pop(ctx, m),
                            child: Text(AppFormatters.shortMonthOnly(m)),
                          )
                        : OutlinedButton(
                            onPressed: () => Navigator.pop(ctx, m),
                            child: Text(AppFormatters.shortMonthOnly(m)),
                          );
                  },
                ),
              ),
            );
          },
        );
      },
    );
    if (picked != null) {
      await controller.selectMonth(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Mes anterior',
            icon: const Icon(Icons.chevron_left),
            visualDensity: VisualDensity.compact,
            onPressed: controller.previousMonth,
          ),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _pickMonth(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  Text(
                    AppFormatters.monthYear(controller.selectedMonth),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Mes siguiente',
            icon: const Icon(Icons.chevron_right),
            visualDensity: VisualDensity.compact,
            onPressed: controller.nextMonth,
          ),
        ],
      ),
    );
  }
}

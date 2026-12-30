import 'package:material_ui/material_ui.dart';

import '../data/icon_catalog.dart';
import '../models/models.dart';
import '../state/finance_controller.dart';
import '../utils/formatters.dart';
import '../widgets/charts.dart';
import '../widgets/month_selector.dart';

class SummariesScreen extends StatefulWidget {
  const SummariesScreen({super.key, required this.controller});

  final FinanceController controller;

  @override
  State<SummariesScreen> createState() => _SummariesScreenState();
}

class _SummariesScreenState extends State<SummariesScreen> {
  TransactionType _chartType = TransactionType.expense;
  String? _selectedCategoryId;
  final Set<String> _expandedCategoryIds = {};

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final theme = Theme.of(context);
    final symbol = ctrl.settings.currencySymbol;
    final summaries = ctrl.categorySummaries(_chartType);
    final totalForType = _chartType == TransactionType.expense
        ? ctrl.totalExpense
        : ctrl.totalIncome;
    final pmSummaries = ctrl.paymentMethodSummaries();
    final trends = ctrl.monthlyTrends(months: 6);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: const Text(
            'Resúmenes',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Center(child: MonthSelectorBar(controller: ctrl)),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // 1. Gráfico de torta + desglose por categoría y subcategoría
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Distribución por categoría',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<TransactionType>(
                        segments: const [
                          ButtonSegment(
                            value: TransactionType.expense,
                            label: Text('Gastos'),
                          ),
                          ButtonSegment(
                            value: TransactionType.income,
                            label: Text('Ingresos'),
                          ),
                        ],
                        selected: {_chartType},
                        onSelectionChanged: (s) {
                          setState(() {
                            _chartType = s.first;
                            _selectedCategoryId = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      if (summaries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Column(
                            children: [
                              Icon(
                                Icons.pie_chart_outline,
                                size: 48,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Sin ${_chartType.pluralLabel.toLowerCase()} en este mes',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        CategoryDonutChart(
                          summaries: summaries,
                          total: totalForType,
                          currencySymbol: symbol,
                          selectedCategoryId: _selectedCategoryId,
                          centerLabel: _chartType == TransactionType.expense
                              ? 'Total gastos'
                              : 'Total ingresos',
                          onSelectCategory: (id) {
                            setState(() {
                              _selectedCategoryId = id;
                              if (id != null) {
                                _expandedCategoryIds.add(id);
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                'Categoría / Subcategoría',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Cant.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                'Monto',
                                textAlign: TextAlign.right,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...summaries.map((catSum) {
                          final catColor = Color(catSum.category.colorValue);
                          final isExpanded = _expandedCategoryIds.contains(
                            catSum.category.id,
                          );
                          final isSelected =
                              _selectedCategoryId == catSum.category.id;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? catColor.withValues(alpha: 0.08)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    setState(() {
                                      _selectedCategoryId = isSelected
                                          ? null
                                          : catSum.category.id;
                                      if (isExpanded) {
                                        _expandedCategoryIds.remove(
                                          catSum.category.id,
                                        );
                                      } else {
                                        _expandedCategoryIds.add(
                                          catSum.category.id,
                                        );
                                      }
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 15,
                                          backgroundColor: catColor.withValues(
                                            alpha: 0.16,
                                          ),
                                          child: Icon(
                                            IconCatalog.iconFor(
                                              catSum.category.iconKey,
                                            ),
                                            size: 16,
                                            color: catColor,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          flex: 5,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                catSum.category.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: LinearProgressIndicator(
                                                  value:
                                                      (catSum.percentage / 100)
                                                          .clamp(0.0, 1.0),
                                                  minHeight: 5,
                                                  color: catColor,
                                                  backgroundColor: catColor
                                                      .withValues(alpha: 0.14),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '${catSum.count}',
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                AppFormatters.currency(
                                                  catSum.amount,
                                                  symbol: symbol,
                                                ),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                AppFormatters.percent(
                                                  catSum.percentage,
                                                ),
                                                style:
                                                    theme.textTheme.labelSmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          isExpanded
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          size: 18,
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (isExpanded)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 36,
                                      right: 12,
                                      bottom: 8,
                                    ),
                                    child: Column(
                                      children: catSum.subcategories.map((sub) {
                                        final subName =
                                            sub.subcategory?.name ??
                                            'Sin subcategoría';
                                        final subIcon =
                                            sub.subcategory?.iconKey ??
                                            catSum.category.iconKey;
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                IconCatalog.iconFor(subIcon),
                                                size: 15,
                                                color: catColor,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                flex: 5,
                                                child: Text(
                                                  subName,
                                                  style:
                                                      theme.textTheme.bodySmall,
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Text(
                                                  '${sub.count}',
                                                  textAlign: TextAlign.center,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall,
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  '${AppFormatters.currency(sub.amount, symbol: symbol)} (${AppFormatters.percent(sub.percentageOfCategory)})',
                                                  textAlign: TextAlign.right,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Tabla y barras por Forma de Pago
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Resumen por forma de pago',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (pmSummaries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Sin movimientos en este mes',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      else ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Text(
                                  'Medio de pago',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'Gastos',
                                  textAlign: TextAlign.right,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'Ingresos',
                                  textAlign: TextAlign.right,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 8),
                        ...pmSummaries.map((item) {
                          final pmColor = Color(item.paymentMethod.colorValue);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: pmColor.withValues(
                                          alpha: 0.16,
                                        ),
                                        child: Icon(
                                          IconCatalog.iconFor(
                                            item.paymentMethod.iconKey,
                                          ),
                                          size: 15,
                                          color: pmColor,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.paymentMethod.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                              child: LinearProgressIndicator(
                                                value:
                                                    (item.expensePercentage /
                                                            100)
                                                        .clamp(0.0, 1.0),
                                                minHeight: 4,
                                                color: pmColor,
                                                backgroundColor: pmColor
                                                    .withValues(alpha: 0.14),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${item.count} ${item.count == 1 ? 'op.' : 'ops.'} • ${AppFormatters.percent(item.expensePercentage)}',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    AppFormatters.currency(
                                      item.expenseAmount,
                                      symbol: symbol,
                                    ),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    item.incomeAmount > 0
                                        ? AppFormatters.currency(
                                            item.incomeAmount,
                                            symbol: symbol,
                                          )
                                        : '-',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: item.incomeAmount > 0
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: item.incomeAmount > 0
                                          ? const Color(0xFF2E7D32)
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Evolución mensual (Gráfico de barras + Tabla comparativa)
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Evolución últimos 6 meses',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      MonthlyBarChart(
                        trends: trends,
                        currencySymbol: symbol,
                      ),
                      const SizedBox(height: 14),
                      const Divider(),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 16,
                          horizontalMargin: 4,
                          headingRowHeight: 36,
                          dataRowMinHeight: 40,
                          dataRowMaxHeight: 46,
                          columns: const [
                            DataColumn(label: Text('Mes')),
                            DataColumn(label: Text('Ingresos'), numeric: true),
                            DataColumn(label: Text('Gastos'), numeric: true),
                            DataColumn(label: Text('Balance'), numeric: true),
                          ],
                          rows: trends.reversed.map((t) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    AppFormatters.shortMonth(t.month),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    AppFormatters.currency(
                                      t.income,
                                      symbol: symbol,
                                    ),
                                    style: const TextStyle(
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    AppFormatters.currency(
                                      t.expense,
                                      symbol: symbol,
                                    ),
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    AppFormatters.currency(
                                      t.balance,
                                      symbol: symbol,
                                      showSign: t.balance < 0,
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: t.balance >= 0
                                          ? const Color(0xFF2E7D32)
                                          : theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

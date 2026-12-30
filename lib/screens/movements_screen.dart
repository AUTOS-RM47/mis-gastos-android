import 'package:material_ui/material_ui.dart';

import '../data/icon_catalog.dart';
import '../models/models.dart';
import '../state/finance_controller.dart';
import '../utils/formatters.dart';
import '../widgets/month_selector.dart';
import '../widgets/transaction_sheet.dart';

class MovementsScreen extends StatefulWidget {
  const MovementsScreen({super.key, required this.controller});

  final FinanceController controller;

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  bool _showSearch = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final theme = Theme.of(context);
    final symbol = ctrl.settings.currencySymbol;
    final txs = ctrl.filteredTransactions;

    // Group transactions by day
    final Map<String, List<MoneyTransaction>> grouped = {};
    for (final tx in txs) {
      final key = '${tx.date.year}-${tx.date.month}-${tx.date.day}';
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: const Text(
            'Mis Gastos',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Buscar',
              icon: Icon(_showSearch ? Icons.close : Icons.search),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchCtrl.clear();
                    ctrl.setFilters(query: '');
                  }
                });
              },
            ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(_showSearch ? 104 : 50),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
              child: Column(
                children: [
                  Center(child: MonthSelectorBar(controller: ctrl)),
                  if (_showSearch) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Buscar por categoría, nota o pago...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        isDense: true,
                        filled: true,
                        fillColor: theme.colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (v) => ctrl.setFilters(query: v),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _BalanceHeroCard(
              income: ctrl.totalIncome,
              expense: ctrl.totalExpense,
              balance: ctrl.balance,
              symbol: symbol,
              onQuickAddExpense: () => showTransactionSheet(
                context: context,
                controller: ctrl,
                initialType: TransactionType.expense,
              ),
              onQuickAddIncome: () => showTransactionSheet(
                context: context,
                controller: ctrl,
                initialType: TransactionType.income,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todos'),
                  selected: ctrl.typeFilter == null,
                  onSelected: (_) => ctrl.setFilters(clearType: true),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Gastos'),
                  selected: ctrl.typeFilter == TransactionType.expense,
                  onSelected: (_) => ctrl.setFilters(
                    type: ctrl.typeFilter == TransactionType.expense
                        ? null
                        : TransactionType.expense,
                    clearType: ctrl.typeFilter == TransactionType.expense,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Ingresos'),
                  selected: ctrl.typeFilter == TransactionType.income,
                  onSelected: (_) => ctrl.setFilters(
                    type: ctrl.typeFilter == TransactionType.income
                        ? null
                        : TransactionType.income,
                    clearType: ctrl.typeFilter == TransactionType.income,
                  ),
                ),
                const SizedBox(width: 12),
                ...ctrl.activePaymentMethods.map((pm) {
                  final selected = ctrl.paymentMethodFilterId == pm.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(
                        IconCatalog.iconFor(pm.iconKey),
                        size: 16,
                        color: Color(pm.colorValue),
                      ),
                      label: Text(pm.name),
                      selected: selected,
                      onSelected: (_) => ctrl.setFilters(
                        paymentMethodId: selected ? null : pm.id,
                        clearPaymentMethod: selected,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        if (txs.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ctrl.monthTransactions.isEmpty
                        ? 'Sin movimientos en ${AppFormatters.monthYear(ctrl.selectedMonth)}'
                        : 'No hay resultados con los filtros actuales',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ctrl.monthTransactions.isEmpty
                        ? 'Tocá "Nuevo" para registrar un gasto o ingreso en segundos.'
                        : 'Probá limpiando los filtros para ver todos tus movimientos.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (ctrl.monthTransactions.isEmpty) ...[
                    FilledButton.icon(
                      onPressed: () => showTransactionSheet(
                        context: context,
                        controller: ctrl,
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar primer movimiento'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: ctrl.loadSampleData,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Cargar datos de ejemplo'),
                    ),
                  ] else
                    OutlinedButton.icon(
                      onPressed: () {
                        _searchCtrl.clear();
                        ctrl.clearFilters();
                      },
                      icon: const Icon(Icons.filter_alt_off),
                      label: const Text('Limpiar filtros'),
                    ),
                ],
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: grouped.length,
            itemBuilder: (context, groupIndex) {
              final dayTxs = grouped.values.elementAt(groupIndex);
              final dayDate = dayTxs.first.date;
              double dayNet = 0;
              for (final t in dayTxs) {
                dayNet += t.type == TransactionType.income
                    ? t.amount
                    : -t.amount;
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Text(
                            AppFormatters.dayHeader(dayDate),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            AppFormatters.currency(
                              dayNet,
                              symbol: symbol,
                              showSign: true,
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: dayNet >= 0
                                  ? const Color(0xFF2E7D32)
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Card(
                      margin: EdgeInsets.zero,
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < dayTxs.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                indent: 64,
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.4),
                              ),
                            _TransactionTile(
                              tx: dayTxs[i],
                              controller: ctrl,
                              symbol: symbol,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 88)),
      ],
    );
  }
}

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.income,
    required this.expense,
    required this.balance,
    required this.symbol,
    required this.onQuickAddExpense,
    required this.onQuickAddIncome,
  });

  final double income;
  final double expense;
  final double balance;
  final String symbol;
  final VoidCallback onQuickAddExpense;
  final VoidCallback onQuickAddIncome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Balance del mes',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppFormatters.currency(balance, symbol: symbol, showSign: balance < 0),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: balance >= 0
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onQuickAddIncome,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 15,
                            backgroundColor: Color(0x222E7D32),
                            child: Icon(
                              Icons.arrow_upward,
                              size: 16,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ingresos',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  AppFormatters.currency(income, symbol: symbol),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onQuickAddExpense,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: theme.colorScheme.error.withValues(
                              alpha: 0.14,
                            ),
                            child: Icon(
                              Icons.arrow_downward,
                              size: 16,
                              color: theme.colorScheme.error,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gastos',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  AppFormatters.currency(expense, symbol: symbol),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.tx,
    required this.controller,
    required this.symbol,
  });

  final MoneyTransaction tx;
  final FinanceController controller;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cat = controller.findCategory(tx.categoryId);
    final sub = controller.findSubcategory(tx.subcategoryId);
    final pm = controller.findPaymentMethod(tx.paymentMethodId);

    final catColor = Color(cat?.colorValue ?? 0xFF546E7A);
    final iconKey = sub?.iconKey ?? cat?.iconKey ?? 'receipt_long';
    final title = sub?.name ?? cat?.name ?? 'Movimiento';
    final subtitleParts = <String>[
      if (sub != null && cat != null) cat.name,
      if (tx.note.isNotEmpty) tx.note,
    ];

    final isIncome = tx.type == TransactionType.income;
    final amountColor = isIncome
        ? const Color(0xFF2E7D32)
        : theme.colorScheme.onSurface;

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: theme.colorScheme.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) async {
        await controller.deleteTransaction(tx.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Movimiento "$title" eliminado'),
              action: SnackBarAction(
                label: 'Deshacer',
                onPressed: () => controller.saveTransaction(tx),
              ),
            ),
          );
        }
      },
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        onTap: () => showTransactionSheet(
          context: context,
          controller: controller,
          existing: tx,
        ),
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: catColor.withValues(alpha: 0.16),
              child: Icon(
                IconCatalog.iconFor(iconKey),
                color: catColor,
                size: 22,
              ),
            ),
            if (sub != null && cat != null)
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: catColor,
                    child: Icon(
                      IconCatalog.iconFor(cat.iconKey),
                      size: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (subtitleParts.isNotEmpty)
              Text(
                subtitleParts.join(' • '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (pm != null)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      IconCatalog.iconFor(pm.iconKey),
                      size: 13,
                      color: Color(pm.colorValue),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      pm.name,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Color(pm.colorValue),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'} ${AppFormatters.currency(tx.amount, symbol: symbol)}',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: amountColor,
          ),
        ),
      ),
    );
  }
}

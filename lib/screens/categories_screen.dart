import 'package:material_ui/material_ui.dart';

import '../data/icon_catalog.dart';
import '../models/models.dart';
import '../state/finance_controller.dart';
import '../widgets/icon_color_picker.dart';

enum _ManageTab { expense, income, paymentMethods }

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.controller});

  final FinanceController controller;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  _ManageTab _tab = _ManageTab.expense;

  Future<void> _addOrEditCategory({
    Category? existing,
    required TransactionType type,
  }) async {
    final res = await showIconEntityEditorDialog(
      context: context,
      title: existing == null ? 'Nueva categoría' : 'Editar categoría',
      nameLabel: 'Nombre de categoría',
      initialName: existing?.name ?? '',
      initialIconKey: existing?.iconKey ?? 'category',
      initialColorValue: existing?.colorValue ?? IconCatalog.palette.first,
    );
    if (res == null) return;
    final cat = Category(
      id: existing?.id ?? widget.controller.nextId('cat'),
      name: res.name,
      type: existing?.type ?? type,
      iconKey: res.iconKey,
      colorValue: res.colorValue,
      sortOrder:
          existing?.sortOrder ?? widget.controller.categoriesByType(type).length,
    );
    await widget.controller.saveCategory(cat);
  }

  Future<void> _confirmDeleteCategory(Category cat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar "${cat.name}"?'),
        content: const Text(
          'Si ya tiene movimientos cargados se ocultará para no perder tus resúmenes anteriores.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.deleteCategory(cat.id);
    }
  }

  Future<void> _addOrEditSubcategory({
    required Category parent,
    Subcategory? existing,
  }) async {
    final res = await showIconEntityEditorDialog(
      context: context,
      title: existing == null ? 'Nueva subcategoría' : 'Editar subcategoría',
      nameLabel: 'Nombre de subcategoría',
      initialName: existing?.name ?? '',
      initialIconKey: existing?.iconKey ?? parent.iconKey,
      initialColorValue: parent.colorValue,
      showColorPicker: false,
    );
    if (res == null) return;
    final sub = Subcategory(
      id: existing?.id ?? widget.controller.nextId('sub'),
      categoryId: parent.id,
      name: res.name,
      iconKey: res.iconKey,
      sortOrder:
          existing?.sortOrder ??
          widget.controller.subcategoriesFor(parent.id).length,
    );
    await widget.controller.saveSubcategory(sub);
  }

  Future<void> _showSubcategoryActions(Category parent, Subcategory sub) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                IconCatalog.iconFor(sub.iconKey),
                color: Color(parent.colorValue),
              ),
              title: Text(
                sub.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Subcategoría de ${parent.name}'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar nombre o icono'),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Eliminar subcategoría',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await _addOrEditSubcategory(parent: parent, existing: sub);
    } else if (action == 'delete') {
      await widget.controller.deleteSubcategory(sub.id);
    }
  }

  Future<void> _addOrEditPaymentMethod({PaymentMethod? existing}) async {
    final res = await showIconEntityEditorDialog(
      context: context,
      title: existing == null ? 'Nueva forma de pago' : 'Editar forma de pago',
      nameLabel: 'Nombre (ej. Efectivo, Mercado Pago)',
      initialName: existing?.name ?? '',
      initialIconKey: existing?.iconKey ?? 'account_balance_wallet',
      initialColorValue: existing?.colorValue ?? 0xFF009EE3,
    );
    if (res == null) return;
    final pm = PaymentMethod(
      id: existing?.id ?? widget.controller.nextId('pm'),
      name: res.name,
      iconKey: res.iconKey,
      colorValue: res.colorValue,
      sortOrder:
          existing?.sortOrder ?? widget.controller.activePaymentMethods.length,
    );
    await widget.controller.savePaymentMethod(pm);
  }

  Future<void> _confirmDeletePaymentMethod(PaymentMethod pm) async {
    if (widget.controller.activePaymentMethods.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe quedar al menos una forma de pago activa'),
        ),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar "${pm.name}"?'),
        content: const Text(
          'Si ya tiene movimientos cargados se ocultará para conservar tu historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.deletePaymentMethod(pm.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: const Text(
            'Categorías y Pagos',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SegmentedButton<_ManageTab>(
                segments: const [
                  ButtonSegment(
                    value: _ManageTab.expense,
                    label: Text('Gastos'),
                  ),
                  ButtonSegment(
                    value: _ManageTab.income,
                    label: Text('Ingresos'),
                  ),
                  ButtonSegment(
                    value: _ManageTab.paymentMethods,
                    label: Text('Pagos'),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
            ),
          ),
        ),
        if (_tab == _ManageTab.paymentMethods)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                FilledButton.tonalIcon(
                  onPressed: () => _addOrEditPaymentMethod(),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar forma de pago'),
                ),
                const SizedBox(height: 12),
                ...ctrl.activePaymentMethods.map((pm) {
                  final pmColor = Color(pm.colorValue);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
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
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: pmColor.withValues(alpha: 0.16),
                        child: Icon(
                          IconCatalog.iconFor(pm.iconKey),
                          color: pmColor,
                        ),
                      ),
                      title: Text(
                        pm.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Editar',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _addOrEditPaymentMethod(existing: pm),
                          ),
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: Icon(
                              Icons.delete_outline,
                              color: theme.colorScheme.error,
                            ),
                            onPressed: () => _confirmDeletePaymentMethod(pm),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ]),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                FilledButton.tonalIcon(
                  onPressed: () => _addOrEditCategory(
                    type: _tab == _ManageTab.expense
                        ? TransactionType.expense
                        : TransactionType.income,
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(
                    _tab == _ManageTab.expense
                        ? 'Nueva categoría de gasto'
                        : 'Nueva categoría de ingreso',
                  ),
                ),
                const SizedBox(height: 12),
                ...ctrl
                    .categoriesByType(
                      _tab == _ManageTab.expense
                          ? TransactionType.expense
                          : TransactionType.income,
                    )
                    .map((cat) {
                      final catColor = Color(cat.colorValue);
                      final subs = ctrl.subcategoriesFor(cat.id);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        color: theme.colorScheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: theme.colorScheme.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: catColor.withValues(
                                      alpha: 0.16,
                                    ),
                                    child: Icon(
                                      IconCatalog.iconFor(cat.iconKey),
                                      color: catColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cat.name,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        Text(
                                          '${subs.length} ${subs.length == 1 ? 'subcategoría' : 'subcategorías'}',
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
                                  IconButton(
                                    tooltip: 'Editar categoría',
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _addOrEditCategory(
                                      existing: cat,
                                      type: cat.type,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Eliminar categoría',
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: theme.colorScheme.error,
                                    ),
                                    onPressed: () =>
                                        _confirmDeleteCategory(cat),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ...subs.map((sub) {
                                    return ActionChip(
                                      avatar: Icon(
                                        IconCatalog.iconFor(sub.iconKey),
                                        size: 16,
                                        color: catColor,
                                      ),
                                      label: Text(sub.name),
                                      onPressed: () =>
                                          _showSubcategoryActions(cat, sub),
                                    );
                                  }),
                                  ActionChip(
                                    avatar: const Icon(Icons.add, size: 16),
                                    label: const Text('Subcategoría'),
                                    side: BorderSide(
                                      color: catColor.withValues(alpha: 0.5),
                                    ),
                                    onPressed: () =>
                                        _addOrEditSubcategory(parent: cat),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
              ]),
            ),
          ),
      ],
    );
  }
}

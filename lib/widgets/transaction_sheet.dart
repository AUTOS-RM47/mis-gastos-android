import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/icon_catalog.dart';
import '../models/models.dart';
import '../state/finance_controller.dart';
import '../utils/formatters.dart';
import 'icon_color_picker.dart';

Future<void> showTransactionSheet({
  required BuildContext context,
  required FinanceController controller,
  MoneyTransaction? existing,
  TransactionType? initialType,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => TransactionSheet(
      controller: controller,
      existing: existing,
      initialType: initialType,
    ),
  );
}

class TransactionSheet extends StatefulWidget {
  const TransactionSheet({
    super.key,
    required this.controller,
    this.existing,
    this.initialType,
  });

  final FinanceController controller;
  final MoneyTransaction? existing;
  final TransactionType? initialType;

  @override
  State<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends State<TransactionSheet> {
  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  String? _selectedCategoryId;
  String? _selectedSubcategoryId;
  String? _selectedPaymentMethodId;
  late DateTime _selectedDate;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? widget.initialType ?? TransactionType.expense;
    _amountController = TextEditingController(
      text: ex != null
          ? (ex.amount == ex.amount.roundToDouble()
                ? ex.amount.round().toString()
                : ex.amount.toStringAsFixed(2))
          : '',
    );
    _noteController = TextEditingController(text: ex?.note ?? '');
    _selectedCategoryId = ex?.categoryId;
    _selectedSubcategoryId = ex?.subcategoryId;
    _selectedPaymentMethodId =
        ex?.paymentMethodId ??
        widget.controller.settings.defaultPaymentMethodId ??
        widget.controller.activePaymentMethods.firstOrNull?.id;
    _selectedDate =
        ex?.date ??
        DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          12,
          0,
        );

    final cats = widget.controller.categoriesByType(_type);
    if (_selectedCategoryId == null ||
        !cats.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = cats.firstOrNull?.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType newType) {
    if (_type == newType) return;
    setState(() {
      _type = newType;
      final cats = widget.controller.categoriesByType(_type);
      _selectedCategoryId = cats.firstOrNull?.id;
      _selectedSubcategoryId = null;
    });
  }

  double? _parseAmount() {
    final raw = _amountController.text
        .trim()
        .replaceAll(' ', '')
        .replaceAll(',', '.');
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  Future<void> _quickAddSubcategory() async {
    final catId = _selectedCategoryId;
    if (catId == null) return;
    final cat = widget.controller.findCategory(catId);
    final result = await showIconEntityEditorDialog(
      context: context,
      title: 'Nueva subcategoría',
      nameLabel: 'Nombre',
      initialIconKey: cat?.iconKey ?? 'category',
      initialColorValue: cat?.colorValue ?? 0xFF1565C0,
      showColorPicker: false,
    );
    if (result == null) return;
    final sub = Subcategory(
      id: widget.controller.nextId('sub'),
      categoryId: catId,
      name: result.name,
      iconKey: result.iconKey,
      sortOrder: widget.controller.subcategoriesFor(catId).length,
    );
    await widget.controller.saveSubcategory(sub);
    if (mounted) {
      setState(() => _selectedSubcategoryId = sub.id);
    }
  }

  Future<void> _quickAddPaymentMethod() async {
    final result = await showIconEntityEditorDialog(
      context: context,
      title: 'Nueva forma de pago',
      nameLabel: 'Nombre (ej. Ualá, Visa)',
      initialIconKey: 'account_balance_wallet',
      initialColorValue: 0xFF009EE3,
    );
    if (result == null) return;
    final pm = PaymentMethod(
      id: widget.controller.nextId('pm'),
      name: result.name,
      iconKey: result.iconKey,
      colorValue: result.colorValue,
      sortOrder: widget.controller.activePaymentMethods.length,
    );
    await widget.controller.savePaymentMethod(pm);
    if (mounted) {
      setState(() => _selectedPaymentMethodId = pm.id);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day, 12, 0);
      });
    }
  }

  Future<void> _save() async {
    final amount = _parseAmount();
    if (amount == null) {
      setState(() => _errorText = 'Ingresá un monto mayor a 0');
      return;
    }
    if (_selectedCategoryId == null) {
      setState(() => _errorText = 'Elegí una categoría');
      return;
    }
    if (_selectedPaymentMethodId == null) {
      setState(() => _errorText = 'Elegí una forma de pago');
      return;
    }

    final tx = MoneyTransaction(
      id: widget.existing?.id ?? widget.controller.nextId('tx'),
      type: _type,
      amount: amount,
      categoryId: _selectedCategoryId!,
      subcategoryId: _selectedSubcategoryId,
      paymentMethodId: _selectedPaymentMethodId!,
      date: _selectedDate,
      note: _noteController.text.trim(),
    );
    await widget.controller.saveTransaction(tx);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = widget.controller.categoriesByType(_type);
    final selectedCat = _selectedCategoryId != null
        ? widget.controller.findCategory(_selectedCategoryId!)
        : null;
    final subcategories = _selectedCategoryId != null
        ? widget.controller.subcategoriesFor(_selectedCategoryId!)
        : <Subcategory>[];
    final paymentMethods = widget.controller.activePaymentMethods;
    final symbol = widget.controller.settings.currencySymbol;
    final accentColor = _type == TransactionType.expense
        ? theme.colorScheme.error
        : const Color(0xFF2E7D32);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final maxSheetHeight = MediaQuery.of(context).size.height * 0.88;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      widget.existing == null
                          ? 'Nuevo movimiento'
                          : 'Editar movimiento',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (widget.existing != null)
                      IconButton(
                        tooltip: 'Eliminar',
                        icon: Icon(
                          Icons.delete_outline,
                          color: theme.colorScheme.error,
                        ),
                        onPressed: () async {
                          await widget.controller.deleteTransaction(
                            widget.existing!.id,
                          );
                          if (context.mounted) Navigator.pop(context);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<TransactionType>(
                          segments: const [
                            ButtonSegment(
                              value: TransactionType.expense,
                              label: Text('Gasto'),
                              icon: Icon(Icons.arrow_downward),
                            ),
                            ButtonSegment(
                              value: TransactionType.income,
                              label: Text('Ingreso'),
                              icon: Icon(Icons.arrow_upward),
                            ),
                          ],
                          selected: {_type},
                          onSelectionChanged: (set) => _onTypeChanged(set.first),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _amountController,
                          autofocus: widget.existing == null,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                          ],
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                          decoration: InputDecoration(
                            prefixText: '$symbol ',
                            prefixStyle: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                            hintText: '0',
                            labelText: 'Monto',
                            errorText: _errorText,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onChanged: (_) {
                            if (_errorText != null) {
                              setState(() => _errorText = null);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Categoría',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 1.05,
                              ),
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final cat = categories[index];
                            final isSelected = cat.id == _selectedCategoryId;
                            final cColor = Color(cat.colorValue);
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() {
                                  _selectedCategoryId = cat.id;
                                  _selectedSubcategoryId = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? cColor.withValues(alpha: 0.16)
                                      : theme
                                            .colorScheme
                                            .surfaceContainerHighest
                                            .withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        isSelected ? cColor : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: cColor.withValues(
                                        alpha: 0.18,
                                      ),
                                      child: Icon(
                                        IconCatalog.iconFor(cat.iconKey),
                                        size: 18,
                                        color: cColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      cat.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            fontSize: 10.5,
                                            height: 1.1,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        if (selectedCat != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                'Subcategoría (opcional)',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: _quickAddSubcategory,
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('Nueva'),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: subcategories.map((sub) {
                              final isSelected =
                                  sub.id == _selectedSubcategoryId;
                              final catColor = Color(selectedCat.colorValue);
                              return FilterChip(
                                selected: isSelected,
                                showCheckmark: false,
                                avatar: Icon(
                                  IconCatalog.iconFor(sub.iconKey),
                                  size: 18,
                                  color: isSelected
                                      ? catColor
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                                label: Text(sub.name),
                                selectedColor: catColor.withValues(alpha: 0.18),
                                side: BorderSide(
                                  color: isSelected
                                      ? catColor
                                      : theme.colorScheme.outlineVariant,
                                ),
                                onSelected: (val) {
                                  setState(() {
                                    _selectedSubcategoryId = val ? sub.id : null;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'Forma de pago',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _quickAddPaymentMethod,
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Nueva'),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: paymentMethods.map((pm) {
                            final isSelected =
                                pm.id == _selectedPaymentMethodId;
                            final pmColor = Color(pm.colorValue);
                            return ChoiceChip(
                              selected: isSelected,
                              showCheckmark: false,
                              avatar: Icon(
                                IconCatalog.iconFor(pm.iconKey),
                                size: 18,
                                color: isSelected
                                    ? pmColor
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              label: Text(pm.name),
                              selectedColor: pmColor.withValues(alpha: 0.18),
                              side: BorderSide(
                                color: isSelected
                                    ? pmColor
                                    : theme.colorScheme.outlineVariant,
                              ),
                              onSelected: (_) {
                                setState(() => _selectedPaymentMethodId = pm.id);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: Text(
                            '${AppFormatters.dayHeader(_selectedDate)} (${AppFormatters.shortDate(_selectedDate)})',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _noteController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: 'Nota o detalle (opcional)',
                            hintText: 'Ej. Compra semanal, cuota 1/3...',
                            prefixIcon: const Icon(Icons.notes),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: Text(
                    widget.existing == null
                        ? (_type == TransactionType.expense
                              ? 'Guardar gasto'
                              : 'Guardar ingreso')
                        : 'Guardar cambios',
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: accentColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

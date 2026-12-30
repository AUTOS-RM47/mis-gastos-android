import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/icon_catalog.dart';
import '../state/finance_controller.dart';
import '../utils/formatters.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final FinanceController controller;

  Future<void> _editCurrency(BuildContext context) async {
    const presets = [r'$', r'US$', '€', r'R$', r'S/'];
    final customCtrl = TextEditingController(
      text: controller.settings.currencySymbol,
    );
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Símbolo de moneda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets.map((p) {
                return ActionChip(
                  label: Text(p),
                  onPressed: () => Navigator.pop(ctx, p),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: customCtrl,
              decoration: const InputDecoration(
                labelText: 'O escribí otro símbolo',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final val = customCtrl.text.trim();
              if (val.isNotEmpty) Navigator.pop(ctx, val);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (chosen != null) {
      await controller.updateSettings(
        controller.settings.copyWith(currencySymbol: chosen),
      );
    }
  }

  Future<void> _pickDefaultPayment(BuildContext context) async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Forma de pago predeterminada'),
        children: controller.activePaymentMethods.map((pm) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, pm.id),
            child: Row(
              children: [
                Icon(
                  IconCatalog.iconFor(pm.iconKey),
                  color: Color(pm.colorValue),
                ),
                const SizedBox(width: 12),
                Text(pm.name),
              ],
            ),
          );
        }).toList(),
      ),
    );
    if (chosen != null) {
      await controller.updateSettings(
        controller.settings.copyWith(defaultPaymentMethodId: chosen),
      );
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    final csv = controller.exportMonthCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'CSV de ${AppFormatters.monthYear(controller.selectedMonth)}',
        ),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Se copió al portapapeles. Podés pegarlo en Excel, Google Sheets o enviarlo por WhatsApp/mail.',
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    csv,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Listo'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar todos los movimientos?'),
        content: const Text(
          'Se eliminarán todos los gastos e ingresos cargados. Tus categorías y formas de pago se mantendrán intactas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movimientos eliminados')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultPm = controller.settings.defaultPaymentMethodId != null
        ? controller.findPaymentMethod(
            controller.settings.defaultPaymentMethodId!,
          )
        : null;

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          pinned: true,
          title: Text(
            'Ajustes',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Card(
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
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.attach_money),
                      title: const Text('Símbolo de moneda'),
                      subtitle: Text('Actual: ${controller.settings.currencySymbol}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editCurrency(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet_outlined),
                      title: const Text('Forma de pago predeterminada'),
                      subtitle: Text(defaultPm?.name ?? 'Última utilizada'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickDefaultPayment(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.brightness_6_outlined),
                      title: const Text('Tema de la aplicación'),
                      subtitle: Text(
                        switch (controller.settings.themePreference) {
                          'light' => 'Claro',
                          'dark' => 'Oscuro',
                          _ => 'Automático (según el teléfono)',
                        },
                      ),
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'system',
                            icon: Icon(Icons.brightness_auto, size: 16),
                          ),
                          ButtonSegment(
                            value: 'light',
                            icon: Icon(Icons.light_mode, size: 16),
                          ),
                          ButtonSegment(
                            value: 'dark',
                            icon: Icon(Icons.dark_mode, size: 16),
                          ),
                        ],
                        selected: {controller.settings.themePreference},
                        onSelectionChanged: (s) {
                          controller.updateSettings(
                            controller.settings.copyWith(
                              themePreference: s.first,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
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
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.table_view_outlined),
                      title: const Text('Exportar mes actual a CSV'),
                      subtitle: const Text(
                        'Copia una tabla lista para Excel o Google Sheets',
                      ),
                      trailing: const Icon(Icons.copy),
                      onTap: () => _exportCsv(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_awesome),
                      title: const Text('Cargar datos de ejemplo'),
                      subtitle: const Text(
                        'Agrega movimientos de prueba para ver gráficos y tablas',
                      ),
                      onTap: () async {
                        await controller.loadSampleData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Datos de ejemplo cargados'),
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.delete_sweep_outlined,
                        color: theme.colorScheme.error,
                      ),
                      title: Text(
                        'Borrar todos los movimientos',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      subtitle: const Text(
                        'Mantiene tus categorías y formas de pago',
                      ),
                      onTap: () => _confirmClearAll(context),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
